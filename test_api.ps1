# Test API with proper JSON
$headers = @{
    'Authorization' = 'Bearer qQxLebk8jpi_pND'
    'Content-Type' = 'application/json'
}

# Test 1: Get all tours
Write-Host "Testing get_all_tours..." -ForegroundColor Yellow
try {
    $body = '{"action":"get_all_tours"}'
    $result = Invoke-RestMethod -Uri 'https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api' -Method Post -Headers $headers -Body $body
    Write-Host "SUCCESS: get_all_tours" -ForegroundColor Green
    Write-Host "Tours found: $($result.Count)" -ForegroundColor Cyan
    $result | ConvertTo-Json -Depth 3
} catch {
    Write-Host "ERROR: get_all_tours - $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" -NoNewline

# Test 2: Create tour
Write-Host "Testing create_tour..." -ForegroundColor Yellow
try {
    $tourData = @{
        action = "create_tour"
        data = @{
            name = "Test Nevado Trek $(Get-Date -Format 'HHmmss')"
            description = "A test trek to validate API functionality"
            altitude = 5000
            difficulty = 4
            distance = 25
            temperature = "Cold"
            days = 3
            hours = 0
            price_one = 200.00
            price_couple = 350.00
            price_three_to_five = 500.00
            price_six_plus = 600.00
            images = @("https://example.com/img1.jpg")
            includes = @("Guide", "Equipment")
            recommendations = @("Warm clothes")
            status = "active"
        }
    }
    $body = $tourData | ConvertTo-Json -Depth 10
    $result = Invoke-RestMethod -Uri 'https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api' -Method Post -Headers $headers -Body $body
    Write-Host "SUCCESS: create_tour" -ForegroundColor Green
    $result | ConvertTo-Json
} catch {
    Write-Host "ERROR: create_tour - $($_.Exception.Message)" -ForegroundColor Red
}