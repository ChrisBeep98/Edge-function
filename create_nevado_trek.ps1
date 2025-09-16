# Create complete Nevado Trek tour with 5-day itinerary
$headers = @{
    'Authorization' = 'Bearer qQxLebk8jpi_pND'
    'Content-Type' = 'application/json'
}

Write-Host "=== CREATING NEVADO HUASCARÁN CIRCUIT TOUR ===" -ForegroundColor Yellow

# Step 1: Create the tour
Write-Host "`n1. Creating tour..." -ForegroundColor Cyan
$tourData = @{
    action = "create_tour"
    data = @{
        name = "Nevado Huascarán Circuit - 5 Days"
        description = "Experience Peru's highest peak (6,768m) on this challenging 5-day circuit trek through stunning Andean landscapes, glacial lakes, and high-altitude wilderness."
        altitude = 6768
        difficulty = 5
        distance = 45
        temperature = "Very Cold"
        days = 5
        hours = 0
        price_one = 450.00
        price_couple = 800.00
        price_three_to_five = 1200.00
        price_six_plus = 1500.00
        images = @(
            "https://example.com/huascaran_summit.jpg",
            "https://example.com/huascaran_basecamp.jpg",
            "https://example.com/huascaran_glacier.jpg"
        )
        includes = @(
            "Professional mountain guide",
            "High-altitude camping equipment",
            "All meals during trek",
            "Transportation to/from trailhead",
            "Climbing permits",
            "Emergency oxygen"
        )
        recommendations = @(
            "Prior high-altitude experience required",
            "Excellent physical condition mandatory",
            "Warm sleeping bag (-20°C rating)",
            "Mountaineering boots and crampons",
            "Acclimatization in Huaraz recommended"
        )
        status = "active"
    }
}

try {
    $body = $tourData | ConvertTo-Json -Depth 10
    $result = Invoke-RestMethod -Uri 'https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api' -Method Post -Headers $headers -Body $body
    Write-Host "✅ Tour created successfully!" -ForegroundColor Green
} catch {
    Write-Host "❌ Error creating tour: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# Step 2: Get the tour ID
Write-Host "`n2. Finding tour ID..." -ForegroundColor Cyan
try {
    $getAllBody = '{"action":"get_all_tours"}'
    $tours = Invoke-RestMethod -Uri 'https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api' -Method Post -Headers $headers -Body $getAllBody
    $newTour = $tours | Where-Object { $_.name -eq "Nevado Huascarán Circuit - 5 Days" } | Select-Object -First 1
    $tourId = $newTour.id
    Write-Host "✅ Found tour ID: $tourId" -ForegroundColor Green
} catch {
    Write-Host "❌ Error finding tour: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# Step 3: Create 5-day itinerary
Write-Host "`n3. Creating 5-day itinerary..." -ForegroundColor Cyan

# Day 1
$day1Data = @{
    action = "create_itinerary"
    data = @{
        tour_id = $tourId
        day = 1
        activities = @(
            @{
                name = "Equipment Check & Briefing"
                start_time = "08:00"
                end_time = "10:00"
            },
            @{
                name = "Drive to Base Camp (4,300m)"
                start_time = "10:00"
                end_time = "14:00"
            },
            @{
                name = "Acclimatization Hike"
                start_time = "15:00"
                end_time = "17:00"
            }
        )
    }
}

# Day 2
$day2Data = @{
    action = "create_itinerary"
    data = @{
        tour_id = $tourId
        day = 2
        activities = @(
            @{
                name = "Early Morning Ascent to High Camp"
                start_time = "05:00"
                end_time = "12:00"
            },
            @{
                name = "Rest & Hydration at High Camp (5,200m)"
                start_time = "12:00"
                end_time = "15:00"
            },
            @{
                name = "Technical Skills Practice"
                start_time = "15:00"
                end_time = "17:00"
            }
        )
    }
}

# Day 3
$day3Data = @{
    action = "create_itinerary"
    data = @{
        tour_id = $tourId
        day = 3
        activities = @(
            @{
                name = "Summit Push Begins (Pre-dawn start)"
                start_time = "02:00"
                end_time = "12:00"
            },
            @{
                name = "Summit Achievement & Photography"
                start_time = "12:00"
                end_time = "13:00"
            },
            @{
                name = "Descent to High Camp"
                start_time = "13:00"
                end_time = "18:00"
            }
        )
    }
}

# Day 4
$day4Data = @{
    action = "create_itinerary"
    data = @{
        tour_id = $tourId
        day = 4
        activities = @(
            @{
                name = "Pack Camp & Begin Descent"
                start_time = "08:00"
                end_time = "12:00"
            },
            @{
                name = "Return to Base Camp"
                start_time = "12:00"
                end_time = "16:00"
            },
            @{
                name = "Recovery & Celebration Dinner"
                start_time = "18:00"
                end_time = "20:00"
            }
        )
    }
}

# Day 5
$day5Data = @{
    action = "create_itinerary"
    data = @{
        tour_id = $tourId
        day = 5
        activities = @(
            @{
                name = "Final Descent to Trailhead"
                start_time = "09:00"
                end_time = "13:00"
            },
            @{
                name = "Transportation Back to Huaraz"
                start_time = "13:00"
                end_time = "17:00"
            },
            @{
                name = "Trip Debrief & Certificate Ceremony"
                start_time = "17:00"
                end_time = "18:00"
            }
        )
    }
}

# Create all itinerary days
$itineraryDays = @($day1Data, $day2Data, $day3Data, $day4Data, $day5Data)

foreach ($dayData in $itineraryDays) {
    try {
        $body = $dayData | ConvertTo-Json -Depth 10
        $result = Invoke-RestMethod -Uri 'https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api' -Method Post -Headers $headers -Body $body
        Write-Host "✅ Day $($dayData.data.day) itinerary created!" -ForegroundColor Green
    } catch {
        Write-Host "❌ Error creating Day $($dayData.data.day): $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Step 4: Verify the complete tour
Write-Host "`n4. Verifying complete tour setup..." -ForegroundColor Cyan
try {
    $getItinerariesBody = @{
        action = "get_itineraries"
        data = @{
            tour_id = $tourId
        }
    } | ConvertTo-Json -Depth 10
    
    $itineraries = Invoke-RestMethod -Uri 'https://donprqhxuezsyokucfht.supabase.co/functions/v1/nevado-trek-api' -Method Post -Headers $headers -Body $getItinerariesBody
    Write-Host "✅ Complete! Created $($itineraries.Count) itinerary days" -ForegroundColor Green
    
    Write-Host "`n=== TOUR SUMMARY ===" -ForegroundColor Yellow
    Write-Host "Tour ID: $tourId" -ForegroundColor White
    Write-Host "Name: Nevado Huascarán Circuit - 5 Days" -ForegroundColor White
    Write-Host "Difficulty: 5/5 (Expert)" -ForegroundColor White
    Write-Host "Altitude: 6,768m" -ForegroundColor White
    Write-Host "Duration: 5 days" -ForegroundColor White
    Write-Host "Itinerary days created: $($itineraries.Count)" -ForegroundColor White
    Write-Host "Total activities: $($itineraries | ForEach-Object { $_.activities.Count } | Measure-Object -Sum | Select-Object -ExpandProperty Sum)" -ForegroundColor White
    
} catch {
    Write-Host "❌ Error verifying tour: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n🎉 NEVADO HUASCARÁN CIRCUIT TOUR CREATED SUCCESSFULLY! 🎉" -ForegroundColor Green