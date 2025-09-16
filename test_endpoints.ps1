# Test script for Nevado Trek API endpoints
$baseUrl = "https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api"
$token = "qQxLebk8jpi_pND"
$headersAdmin = @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
}
$headersPublic = @{
    "Content-Type" = "application/json"
}

function Test-Endpoint {
    param(
        [string]$TestName,
        [hashtable]$Headers,
        [string]$Action,
        [hashtable]$Data = @{}
    )
    
    $body = @{
        action = $Action
        data = $Data
    } | ConvertTo-Json -Depth 10
    
    try {
        $result = Invoke-RestMethod -Uri $baseUrl -Method Post -Headers $Headers -Body $body
        Write-Host "✓ $TestName - SUCCESS" -ForegroundColor Green
        return @{ success = $true; result = $result }
    }
    catch {
        Write-Host "✗ $TestName - ERROR: $($_.Exception.Message)" -ForegroundColor Red
        return @{ success = $false; error = $_.Exception.Message }
    }
}

Write-Host "=== TESTING NEVADO TREK API ENDPOINTS ===" -ForegroundColor Yellow

# Test 1: Create Tour
$tourData = @{
    name = "Test Tour Automated $(Get-Date -Format 'yyyyMMdd-HHmmss')"
    description = "Automated test tour for endpoint validation"
    altitude = 4200
    difficulty = 3
    distance = 10
    temperature = "Cold"
    days = 2
    hours = 0
    price_one = 100.00
    price_couple = 180.00
    price_three_to_five = 250.00
    price_six_plus = 300.00
    images = @("https://example.com/img1.jpg", "https://example.com/img2.jpg")
    includes = @("Guide", "Transport", "Meals")
    recommendations = @("Warm clothes", "Good boots")
    status = "active"
}

$createTourResult = Test-Endpoint "Create Tour" $headersAdmin "create_tour" $tourData

# Test 2: Get All Tours (to find the created tour ID)
$getAllToursResult = Test-Endpoint "Get All Tours" $headersAdmin "get_all_tours"

if ($getAllToursResult.success) {
    $tours = $getAllToursResult.result
    $testTour = $tours | Where-Object { $_.name -like "Test Tour Automated*" } | Select-Object -Last 1
    $tourId = $testTour.id
    Write-Host "Found test tour with ID: $tourId" -ForegroundColor Cyan
}

if ($tourId) {
    # Test 3: Update Tour
    $updateTourData = @{
        id = $tourId
        description = "Updated description for automated test"
    }
    Test-Endpoint "Update Tour" $headersAdmin "update_tour" $updateTourData

    # Test 4: Create Itinerary
    $itineraryData = @{
        tour_id = $tourId
        day = 1
        activities = @(
            @{
                name = "Morning Hike"
                start_time = "08:00"
                end_time = "12:00"
            },
            @{
                name = "Lunch Break"
                start_time = "12:00"
                end_time = "13:00"
            }
        )
    }
    Test-Endpoint "Create Itinerary Day 1" $headersAdmin "create_itinerary" $itineraryData

    # Test 5: Create second itinerary day
    $itineraryData2 = @{
        tour_id = $tourId
        day = 2
        activities = @(
            @{
                name = "Summit Attempt"
                start_time = "06:00"
                end_time = "14:00"
            }
        )
    }
    Test-Endpoint "Create Itinerary Day 2" $headersAdmin "create_itinerary" $itineraryData2

    # Test 6: Get Itineraries
    $getItinerariesResult = Test-Endpoint "Get Itineraries" $headersAdmin "get_itineraries" @{ tour_id = $tourId }
    
    if ($getItinerariesResult.success) {
        $itineraries = $getItinerariesResult.result
        $itineraryId = $itineraries[0].id
        Write-Host "Found itinerary with ID: $itineraryId" -ForegroundColor Cyan

        # Test 7: Update Itinerary
        $updateItineraryData = @{
            id = $itineraryId
            activities = @(
                @{
                    name = "Updated Morning Hike"
                    start_time = "07:30"
                    end_time = "11:30"
                }
            )
        }
        Test-Endpoint "Update Itinerary" $headersAdmin "update_itinerary" $updateItineraryData
    }

    # Test 8: Create Booking (Public)
    $bookingData = @{
        tour_id = $tourId
        full_name = "John Doe Test"
        phone = "+1234567890"
        nationality = "American"
        number_of_people = 2
        departure_date = "2025-10-20"
        note = "This is a test booking"
    }
    Test-Endpoint "Create Booking (Public)" $headersPublic "create_booking" $bookingData

    # Test 9: Get Bookings
    $getBookingsResult = Test-Endpoint "Get Bookings" $headersAdmin "get_bookings" @{ tour_id = $tourId }
    
    if ($getBookingsResult.success) {
        $bookings = $getBookingsResult.result
        if ($bookings.Count -gt 0) {
            $bookingId = $bookings[0].id
            Write-Host "Found booking with ID: $bookingId" -ForegroundColor Cyan

            # Test 10: Update Booking
            $updateBookingData = @{
                id = $bookingId
                status = "confirmed"
            }
            Test-Endpoint "Update Booking" $headersAdmin "update_booking" $updateBookingData

            # Test 11: Delete Booking
            Test-Endpoint "Delete Booking" $headersAdmin "delete_booking" @{ id = $bookingId }
        }
    }

    # Test 12: Delete Itineraries
    if ($getItinerariesResult.success) {
        foreach ($itinerary in $getItinerariesResult.result) {
            Test-Endpoint "Delete Itinerary ID $($itinerary.id)" $headersAdmin "delete_itinerary" @{ id = $itinerary.id }
        }
    }

    # Test 13: Delete Tour
    Test-Endpoint "Delete Tour" $headersAdmin "delete_tour" @{ id = $tourId }
}

# Test 14: Test unauthorized access
$unauthorizedHeaders = @{
    "Authorization" = "Bearer invalid_token"
    "Content-Type" = "application/json"
}
Test-Endpoint "Unauthorized Access Test" $unauthorizedHeaders "get_all_tours"

# Test 15: Test CORS (OPTIONS request)
try {
    $corsResult = Invoke-RestMethod -Uri $baseUrl -Method Options
    Write-Host "✓ CORS OPTIONS - SUCCESS" -ForegroundColor Green
}
catch {
    Write-Host "✗ CORS OPTIONS - ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "=== TESTING COMPLETED ===" -ForegroundColor Yellow