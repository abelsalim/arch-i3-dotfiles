#!/usr/bin/env bash

URL="https://api.open-meteo.com/v1/forecast?latitude=39.0911&longitude=-9.2586&current_weather=true"

curl -sf "$URL" | python3 -c "
import sys, json

data = json.load(sys.stdin)['current_weather']
code = data['weathercode']
is_day = data.get('is_day', 1)
temp = round(data['temperature'])

if code == 0:
    icon = '☀️' if is_day else '🌙'
elif code in (1, 2, 3):
    icon = '⛅' if is_day else '☁️'
elif code in (45, 48):
    icon = '🌫️'
elif code in (51, 53, 55, 61, 63, 65, 80, 81, 82):
    icon = '🌧️'
elif code >= 95:
    icon = '⛈️'
else:
    icon = '🌡️'

print(f'{icon} {temp}°C')
" 2>/dev/null || true
