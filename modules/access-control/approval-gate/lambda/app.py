import json
import os
import time
import uuid
import re
import boto3
from botocore.exceptions import ClientError
from botocore.config import Config
from decimal import Decimal

TABLE = os.environ["TABLE_NAME"]
BUCKET = os.environ["EVIDENCE_BUCKET"]
PREFIX = os.environ.get("EVIDENCE_PREFIX", "tenants/")
TTL = int(os.environ.get("REQUEST_TTL_SECONDS", "3600"))
PRESIGNED = int(os.environ.get("PRESIGNED_URL_SECONDS", "300"))

dynamo = boto3.resource("dynamodb", region_name="eu-central-1").Table(TABLE)
s3 = boto3.client("s3", region_name="eu-central-1", endpoint_url="https://s3.eu-central-1.amazonaws.com", config=Config(signature_version="s3v4"))

def _clean(obj):
    if isinstance(obj, Decimal):
        return int(obj)
    if isinstance(obj, dict):
        return {k: _clean(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean(v) for v in obj]
    return obj

def _parse_body(event):
    raw = event.get("body") or "{}"
    if isinstance(raw, dict):
        return raw
    if isinstance(raw, str):
        raw = raw.strip().lstrip("\ufeff").strip()
    if isinstance(raw, bytes):
        raw = raw.decode("utf-8-sig", errors="ignore").strip()
    try:
        return json.loads(raw)
    except Exception:
        pass
    try:
        return json.loads(raw.replace('\\"', '"'))
    except Exception:
        return {}

def resp(code, body):
    return {"statusCode": code, "headers": {"Content-Type": "application/json"}, "body": json.dumps(_clean(body))}

def _log(request_id, actor_sub, action, result, extra=None):
    log = {
        "level": "AUDIT",
        "request_id": request_id or "-",
        "actor_sub": actor_sub or "-",
        "action": action,
        "result": result,
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    }
    if extra:
        log.update(extra)
    print(json.dumps(log))

def _identity(event):
    try:
        c = event["requestContext"]["authorizer"]["jwt"]["claims"]
    except Exception:
        return {}, [], ""
    sub = c.get("sub") or ""
    username = c.get("username") or c.get("cognito:username") or ""
    # No fallback tenant: missing tenant must be denied, not defaulted.
    tenant_id = c.get("custom:tenant_id") or c.get("custom:tenantId") or ""
    raw = c.get("cognito:groups") or c.get("groups") or []
    groups = []
    if isinstance(raw, list):
        groups = [str(g).strip().strip('"').strip("'") for g in raw]
    elif isinstance(raw, str):
        s = raw.strip()
        try:
            parsed = json.loads(s)
            if isinstance(parsed, list):
                groups = [str(g).strip().strip('"').strip("'") for g in parsed]
            else:
                groups = [str(parsed).strip()]
        except Exception:
            groups = [p.strip().strip('"').strip("'").strip('[').strip(']') for p in s.split(",") if p.strip()]
    token_use = c.get("token_use", "")
    identity = {"sub": sub, "username": username, "tenant_id": tenant_id}
    return identity, groups, token_use

def _now():
    return int(time.time())

def _iso(ts):
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(ts))

def _get(rid):
    r = dynamo.get_item(Key={"request_id": rid})
    return r.get("Item")

def _is_expired(item):
    return _now() > int(item.get("expires_at", 0))

def validate_object_key(object_key, expected_tenant_id=None):
    if not object_key.startswith("tenants/"):
        return False, "object_key must start with tenants/"
    if "\\" in object_key or any(ord(c) < 32 for c in object_key):
        return False, "Invalid characters in object_key"
    if object_key.startswith("/") or object_key.endswith("/") or "//" in object_key:
        return False, "Invalid path"
    parts = object_key.split("/")
    if len(parts) < 3:
        return False, "object_key too short"
    tenant_id = parts[1]
    if not tenant_id or not re.match(r"^[a-zA-Z0-9_-]+$", tenant_id):
        return False, "Invalid tenant_id"
    if expected_tenant_id and tenant_id != expected_tenant_id:
        return False, "object_key tenant does not match your tenant_id"
    for seg in parts:
        if seg == "" or seg == "." or seg == "..":
            return False, "Invalid path segment"
    return True, ""

def _mark_expired_if_needed(item):
    if item.get("status") == "PENDING" and _is_expired(item):
        try:
            dynamo.update_item(Key={"request_id": item["request_id"]},
                UpdateExpression="SET #s = :exp",
                ConditionExpression="#s = :pending",
                ExpressionAttributeNames={"#s": "status"},
                ExpressionAttributeValues={":exp": "EXPIRED", ":pending": "PENDING"})
            item["status"] = "EXPIRED"
        except ClientError:
            pass
    return item

def create_request(event, identity, groups):
    actor_sub = identity.get("sub", "")
    if "Requester" not in groups:
        _log("-", actor_sub, "create_request", "DENIED_NOT_REQUESTER")
        return resp(403, {"error": "Only Requester group can create requests"})
    try:
        body = _parse_body(event)
    except Exception:
        return resp(400, {"error": "Invalid JSON"})
    object_key = (body.get("object_key") or "").strip()
    object_version_id = (body.get("object_version_id") or "").strip()
    reason = (body.get("reason") or "").strip()
    action = (body.get("action") or "READ_EVIDENCE").strip()
    if not object_key or not reason:
        return resp(400, {"error": "object_key and reason are required"})
    if not object_version_id:
        return resp(400, {"error": "object_version_id is required - approval must bind to a specific version"})
    tenant_id = identity.get("tenant_id", "")
    if not tenant_id:
        _log("-", actor_sub, "create_request", "DENIED_NO_TENANT")
        return resp(403, {"error": "Missing custom:tenant_id in token - user has no tenant assigned"})
    ok, err = validate_object_key(object_key, expected_tenant_id=tenant_id)
    if not ok:
        _log("-", actor_sub, "create_request", "DENIED_INVALID_KEY", {"object_key": object_key})
        return resp(403, {"error": err})
    try:
        resp_head = s3.head_object(Bucket=BUCKET, Key=object_key)
        print(f"DEBUG head VersionId={resp_head.get('VersionId')} expected={object_version_id} key={object_key}")
    except ClientError as e:
        code = e.response["Error"]["Code"]
        if code in ("404", "NoSuchKey", "NoSuchVersion"):
            _log("-", actor_sub, "create_request", "DENIED_NOT_FOUND", {"object_key": object_key, "version_id": object_version_id})
            return resp(404, {"error": "Object version not found in S3"})
        _log("-", actor_sub, "create_request", "DENIED_S3_ERROR", {"s3_code": code})
        return resp(502, {"error": "Could not verify object in S3"})
    rid = "REQ-" + uuid.uuid4().hex[:12].upper()
    now = _now()
    item = {
        "request_id": rid,
        "tenant_id": tenant_id,
        "requester_sub": actor_sub,
        "requester_username": identity.get("username", ""),
        "requester": actor_sub,
        "status": "PENDING",
        "created_at": _iso(now),
        "expires_at": now + TTL,
        "approver_sub": "",
        "approver_username": "",
        "approver": "",
        "decision_time": "",
        "decision_reason": "",
        "object_key": object_key,
        "object_version_id": object_version_id,
        "action": action,
        "reason": reason
    }
    try:
        dynamo.put_item(Item=item, ConditionExpression="attribute_not_exists(request_id)")
    except ClientError as e:
        if e.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return resp(409, {"error": "request_id already exists"})
        raise
    _log(rid, actor_sub, "create_request", "SUCCESS", {"tenant_id": tenant_id, "object_key": object_key, "version_id": object_version_id})
    return resp(201, {"request_id": rid, "status": "PENDING", "expires_at": item["expires_at"], "object_key": object_key, "object_version_id": object_version_id, "action": action})

def get_request_detail(event, identity, groups):
    actor_sub = identity.get("sub", "")
    if "Approver" not in groups:
        return resp(403, {"error": "Only Approver can read request detail"})
    rid = (event.get("pathParameters") or {}).get("id", "")
    if not rid:
        return resp(400, {"error": "Missing id"})
    item = _get(rid)
    if not item:
        return resp(404, {"error": "Request not found"})
    if item.get("tenant_id") and identity.get("tenant_id") and item.get("tenant_id") != identity.get("tenant_id"):
        _log(rid, actor_sub, "get_request_detail", "DENIED_WRONG_TENANT")
        return resp(403, {"error": "Not your tenant"})
    item = _mark_expired_if_needed(item)
    _log(rid, actor_sub, "get_request_detail", "SUCCESS")
    return resp(200, item)

def _decide(event, identity, groups, target):
    actor_sub = identity.get("sub", "")
    if "Approver" not in groups:
        _log("-", actor_sub, target, "DENIED_NOT_APPROVER")
        return resp(403, {"error": "Only Approver group can decide"})
    rid = (event.get("pathParameters") or {}).get("id", "")
    if not rid:
        return resp(400, {"error": "Missing id"})
    body = _parse_body(event)
    decision_reason = (body.get("decision_reason") or "").strip()
    if not decision_reason:
        return resp(400, {"error": "decision_reason is required"})
    item = _get(rid)
    if not item:
        return resp(404, {"error": "Request not found"})
    if item.get("tenant_id") and identity.get("tenant_id") and item.get("tenant_id") != identity.get("tenant_id"):
        _log(rid, actor_sub, target, "DENIED_WRONG_TENANT")
        return resp(403, {"error": "Not your tenant"})
    # Separation of Duties: requester cannot decide their own request.
    requester_sub = item.get("requester_sub") or item.get("requester") or ""
    if requester_sub == actor_sub:
        _log(rid, actor_sub, target, "DENIED_SELF_APPROVAL")
        return resp(403, {"error": "Cannot decide own request - Separation of Duties"})
    if _is_expired(item):
        _mark_expired_if_needed(item)
        return resp(403, {"error": "Request expired"})
    try:
        # Atomic update: only if still PENDING and not expired. Prevents double-decision race.
        dynamo.update_item(Key={"request_id": rid},
            UpdateExpression="SET #s = :new, approver_sub = :ap_sub, approver_username = :ap_user, approver = :ap, decision_time = :dt, decision_reason = :dr",
            ConditionExpression="#s = :pending AND expires_at >= :now",
            ExpressionAttributeNames={"#s": "status"},
            ExpressionAttributeValues={":new": target, ":ap_sub": actor_sub, ":ap_user": identity.get("username", ""), ":ap": actor_sub, ":dt": _iso(_now()), ":dr": decision_reason, ":pending": "PENDING", ":now": _now()})
    except ClientError as e:
        if e.response["Error"]["Code"] == "ConditionalCheckFailedException":
            _log(rid, actor_sub, target, "DENIED_ALREADY_DECIDED")
            return resp(409, {"error": "Request already decided, expired, or not PENDING"})
        raise
    _log(rid, actor_sub, target, "SUCCESS", {"decision_reason": decision_reason})
    return resp(200, {"request_id": rid, "status": target, "approver_sub": actor_sub, "approver_username": identity.get("username", ""), "decision_reason": decision_reason})

def get_access(event, identity, groups):
    actor_sub = identity.get("sub", "")
    rid = (event.get("pathParameters") or {}).get("id", "")
    if not rid:
        return resp(400, {"error": "Missing id"})
    item = _get(rid)
    if not item:
        return resp(404, {"error": "Request not found"})
    requester_sub = item.get("requester_sub") or item.get("requester") or ""
    if requester_sub != actor_sub:
        _log(rid, actor_sub, "get_access", "DENIED_NOT_REQUESTER")
        return resp(403, {"error": "Not your request"})
    if item.get("tenant_id") and identity.get("tenant_id") and item.get("tenant_id") != identity.get("tenant_id"):
        _log(rid, actor_sub, "get_access", "DENIED_WRONG_TENANT")
        return resp(403, {"error": "Not your tenant"})
    if _is_expired(item):
        _mark_expired_if_needed(item)
        _log(rid, actor_sub, "get_access", "DENIED_EXPIRED")
        return resp(403, {"error": "Request expired"})
    if item.get("status") != "APPROVED":
        _log(rid, actor_sub, "get_access", "DENIED_NOT_APPROVED", {"status": str(item.get("status"))})
        return resp(403, {"error": "Request status is " + str(item.get("status")) + ", not APPROVED"})
    object_key = item.get("object_key", "")
    version_id = item.get("object_version_id", "")
    if not version_id:
        _log(rid, actor_sub, "get_access", "DENIED_NO_VERSION")
        return resp(410, {"error": "Request has no object_version_id - created before version binding, re-create request"})
    ok, err = validate_object_key(object_key, expected_tenant_id=identity.get("tenant_id"))
    if not ok:
        return resp(403, {"error": err})
    remaining = int(item.get("expires_at", 0)) - _now()
    if remaining < PRESIGNED:
        _log(rid, actor_sub, "get_access", "DENIED_REMAINING_TOO_SHORT", {"remaining": remaining})
        return resp(410, {"error": "Approval expires too soon to issue 5-minute URL", "remaining_seconds": remaining})
    try:
        resp_head = s3.head_object(Bucket=BUCKET, Key=object_key)
    except ClientError as e:
        code = e.response["Error"]["Code"]
        if code in ("404", "NoSuchKey", "NoSuchVersion"):
            _log(rid, actor_sub, "get_access", "DENIED_VERSION_GONE", {"version_id": version_id})
            return resp(404, {"error": "Approved object version no longer exists"})
        return resp(502, {"error": "Could not verify object in S3"})
    url = s3.generate_presigned_url("get_object", Params={"Bucket": BUCKET, "Key": object_key}, ExpiresIn=PRESIGNED)
    _log(rid, actor_sub, "get_access", "SUCCESS", {"object_key": object_key, "version_id": version_id})
    return resp(200, {"request_id": rid, "object_key": object_key, "object_version_id": version_id, "expires_in_seconds": PRESIGNED, "presigned_url": url})

def handler(event, context):
    identity, groups, token_use = _identity(event)
    if not identity.get("sub"):
        return resp(401, {"error": "Unauthorized - missing/invalid JWT"})
    if token_use not in ("access", "id"):
        return resp(401, {"error": "Only Access or ID Token allowed"})
    http_ctx = event.get("requestContext", {}).get("http", {})
    method = http_ctx.get("method", "")
    path = event.get("rawPath", "")
    if path.startswith("/prod/"):
        path = path[5:]
    elif path == "/prod":
        path = "/"
    if method == "POST" and path == "/request":
        return create_request(event, identity, groups)
    if method == "GET" and path.startswith("/request/"):
        return get_request_detail(event, identity, groups)
    if method == "POST" and path.startswith("/approve/"):
        return _decide(event, identity, groups, "APPROVED")
    if method == "POST" and path.startswith("/reject/"):
        return _decide(event, identity, groups, "REJECTED")
    if method == "GET" and path.startswith("/access/"):
        return get_access(event, identity, groups)
    return resp(404, {"error": "Not found"})