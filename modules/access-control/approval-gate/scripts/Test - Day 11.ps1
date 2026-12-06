# Usage:
#   $env:API_BASE_URL = "https://<API_ID>.execute-api.<REGION>.amazonaws.com/prod"
#   $env:REQUESTER_TOKEN = "<REQUESTER_JWT>"
#   $env:APPROVER_TOKEN = "<APPROVER_JWT>"

$API = $env:API_BASE_URL
$REQ = $env:REQUESTER_TOKEN
$APR = $env:APPROVER_TOKEN

if (-not $API -or -not $REQ -or -not $APR) {
    Write-Host "Missing env variables: API_BASE_URL, REQUESTER_TOKEN, APPROVER_TOKEN"
    exit 1
}

Write-Host "Test 1 - No token -> 401"
curl.exe -s "$API/request/<REQ_ID>"

Write-Host "Test 4 - Requester create"
[System.IO.File]::WriteAllText("$pwd\create.json", '{"object_key":"tenants/<TENANT_ID>/evidence/<FILE>","reason":"audit"}')
$resp = curl.exe -s -X POST "$API/request" -H "Authorization: $REQ" -H "Content-Type: application/json" --data-binary "@create.json"
$resp
$ID = ($resp | ConvertFrom-Json).request_id
Write-Host "Created ID: $ID"

Write-Host "Test 5 - Requester approve -> 403"
curl.exe -s -X POST "$API/approve/$ID" -H "Authorization: $REQ" -H "Content-Type: application/json" --data-binary "@approve.json"

Write-Host "Test 7 - Approver GET -> 200"
curl.exe -s -X GET "$API/request/$ID" -H "Authorization: $APR"

Write-Host "Test 9 - Approver approve -> 200 APPROVED"
[System.IO.File]::WriteAllText("$pwd\approve.json", '{"decision_reason":"Approved for audit, verified"}')
curl.exe -s -X POST "$API/approve/$ID" -H "Authorization: $APR" -H "Content-Type: application/json" --data-binary "@approve.json"

Write-Host "Test 11 - Requester GET access -> 200 presigned_url 300s"
curl.exe -s -X GET "$API/access/$ID" -H "Authorization: $REQ"