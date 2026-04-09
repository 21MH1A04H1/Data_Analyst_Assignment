def convert_minutes(total_minutes):
    # Logic: Hours = integer division by 60, Minutes = remainder
    hours = total_minutes // 60
    minutes = total_minutes % 60
    return f"{hours} hrs {minutes} minutes"

# Examples provided in the PDF
print(convert_minutes(130)) # Output: 2 hrs 10 minutes
print(convert_minutes(110)) # Output: 1 hrs 50 minutes