globals [
  earth-top    ;; y coordinate of top row of earth
  sky-top
]

turtles-own [energy]
apples-own [apple-id]
appletrees-own [appletree-id]
bananas-own [banana-id]
bananatrees-own [bananatree-id]
pumpkins-own [pumpkin-id]
strawberries-own [strawberry-id]

breed [rays ray]
breed [raindrops raindrop]
breed [appletrees appletree]
breed [bananatrees bananatree]
breed [apples apple]
breed [bananas banana]
breed [pumpkins pumpkin]
breed [strawberries strawberry]

to setup
  clear-all
  set-default-shape rays "ray"
  set-default-shape raindrops "line"
  setup-patches
  reset-ticks
end

to go
  run-temperature
  run-humidity
  run-sunshine
  run-rain
  check-soil
  ask patches with [pycor < earth-top - 2]
    [ update-soil ]
  tick
end

to setup-patches
  set earth-top 0
  ask patches [  ;; set colors for the different sections of the world
    if pycor > earth-top
      [ set pcolor blue + 2 ] ;; sky
    if pycor >= earth-top - 2 and pycor < earth-top + 1
      [ set pcolor green ] ;; grass
    if pycor < earth-top - 2 ;; earth
      [ update-soil ]
  ]
end


to run-temperature
  if temperature < -40 or temperature > 90 [
    ask appletrees [die]
    ask apples [die]
  ]
  if temperature < 22 or temperature > 115 [
    ask bananatrees [die]
    ask bananas [die]
  ]
  if temperature < 50 or temperature > 105 [
    ask pumpkins [die]
  ]
  if temperature < 30 or temperature > 100 [
    ask strawberries [die]
  ]
end

to run-humidity
  if humidity < 50 or humidity > 85 [
    ask appletrees [die]
    ask apples [die]
  ]
  if humidity < 50 [
    ask bananatrees [die]
    ask bananas [die]
  ]
  if humidity < 50 or humidity > 80 [
    ask pumpkins [die]
    ask strawberries [die]
  ]
end

to run-sunshine
  ask rays [
    if pycor = earth-top + 1 [ die ]  ;; kill them off when they reach the ground
    fd 0.3                        ;; otherwise keep moving
  ]
  create-sunshine  ;; start new sun rays from top

  ask appletrees [
    if any? appletrees-here with [shape = "plant medium"] and any? rays-here and temperature <= 85 and temperature >= 50 and humidity <= 80 and humidity >= 60 and soil-pH <= 7.0 and soil-pH >= 5.8 [
      set shape "plant"
      set color green - 1
      set size 5
      setxy pxcor pycor + 1
      ask rays-here [die]
    ]
    if any? appletrees-here with [shape = "plant"] and any? rays-here and temperature <= 85 and temperature >= 50 and humidity <= 80 and humidity >= 60 and soil-pH <= 7.0 and soil-pH >= 5.8 [
      set shape "tree"
      set color green - 1
      set size 10
      setxy pxcor pycor + 2
      ask rays-here [die]
    ]
  ]
  ask apples [
    if any? appletrees-here with [shape = "tree"] [
      set size 2
      setxy pxcor pycor + 1
    ]
  ]

  ask bananatrees [
    if any? bananatrees-here with [shape = "plant medium"] and any? rays-here and temperature <= 95 and temperature >= 75 and humidity >= 50 and soil-pH <= 6.5 and soil-pH >= 5.5  [
      set shape "plant"
      set color green - 1
      set size 5
      ask rays-here [die]
      setxy pxcor pycor + 1
    ]
    if any? bananatrees-here with [shape = "plant"] and any? rays-here and temperature <= 95 and temperature >= 75 and humidity >= 50 and soil-pH <= 6.5 and soil-pH >= 5.5 [
      set shape "tree"
      set color green - 1
      set size 10
      setxy pxcor pycor + 2
      ask rays-here [die]
    ]
  ]
  ask bananas [
    if any? bananatrees-here with [shape = "tree"] [
      set size 2
      setxy pxcor pycor + 1
    ]
  ]

  ask pumpkins [
    if any? pumpkins-here with [shape = "plant small"]  and any? rays-here and temperature <= 95 and temperature >= 65 and humidity <= 80 and humidity >= 60 and soil-pH <= 6.8 and soil-pH >= 6.0 [
        set shape "plant medium"
            set color green - 1
            set size 3
      ask rays-here [die]
    ]
    if any? pumpkins-here with [shape = "plant medium"] and any? rays-here and temperature <= 95 and temperature >= 65 and humidity <= 80 and humidity >= 60 and soil-pH <= 6.8 and soil-pH >= 6.0 [
        set shape "pumpkin"
            set color orange
            set size 3
      ask rays-here [die]
      ]
  ]

  ask strawberries [
    if any? strawberries-here with [shape = "plant small"]  and any? rays-here and temperature <= 80 and temperature >= 50 and humidity <= 75 and humidity >= 60 and soil-pH <= 6.9 and soil-pH >= 5.5 [
        set shape "plant medium"
            set color green - 1
            set size 3
      ask rays-here [die]
    ]
    if any? strawberries-here with [shape = "plant medium"] and any? rays-here and temperature <= 80 and temperature >= 50 and humidity <= 75 and humidity >= 60 and soil-pH <= 6.9 and soil-pH >= 5.5 [
        set shape "strawberry"
            set color red
            set size 2
      ask rays-here [die]
      setxy pxcor pycor - 1
      ]
  ]

end

to create-sunshine
  ;; don't necessarily create a ray each tick
  ;; as brightness gets higher make more
  if 10 * sun-brightness > random 50 [
    create-rays 1 [
      set heading 160
      set color yellow
      ;; rays only come from a small area
      ;; near the top of the world
      setxy (random 100) + min-pxcor max-pycor
    ]
  ]
end

to run-rain
  ask raindrops [
    if pycor = earth-top + 1 [ die ]
    fd 1


  ]
  create-rain

  ask appletrees [
    if any? appletrees-here with [shape = "plant medium"] and any? raindrops-here and temperature <= 85 and temperature >= 50 and humidity <= 80 and humidity >= 60 and soil-pH <= 7.0 and soil-pH >= 5.8 [
      set shape "plant"
      set color green - 1
      set size 5
      setxy pxcor pycor + 1
      ask raindrops-here [die]
    ]
    if any? appletrees-here with [shape = "plant"] and any? raindrops-here and temperature <= 85 and temperature >= 50 and humidity <= 80 and humidity >= 60 and soil-pH <= 7.0 and soil-pH >= 5.8 [
      set shape "tree"
      set color green - 1
      set size 10
      setxy pxcor pycor + 2
      ask raindrops-here [die]
    ]
  ]
  ask apples [
    if any? appletrees-here with [shape = "tree"] [
      set size 2
      setxy pxcor pycor + 1
    ]
  ]

  ask bananatrees [
    if any? bananatrees-here with [shape = "plant medium"] and any? raindrops-here and temperature <= 95 and temperature >= 75 and humidity >= 50 and soil-pH <= 6.5 and soil-pH >= 5.5 [
      set shape "plant"
      set color green - 1
      set size 5
      ask raindrops-here [die]
      setxy pxcor pycor + 1
    ]
    if any? bananatrees-here with [shape = "plant"] and any? raindrops-here and temperature <= 95 and temperature >= 75 and humidity >= 50 and soil-pH <= 6.5 and soil-pH >= 5.5 [
      set shape "tree"
      set color green - 1
      set size 10
      setxy pxcor pycor + 2
      ask raindrops-here [die]
    ]
  ]
  ask bananas [
    if any? bananatrees-here with [shape = "tree"] [
      set size 2
      setxy pxcor pycor + 1
    ]
  ]

  ask pumpkins [
    if any? pumpkins-here with [shape = "plant small"]  and any? raindrops-here and temperature <= 95 and temperature >= 65 and humidity <= 80 and humidity >= 60 and soil-pH <= 6.8 and soil-pH >= 6.0 [
        set shape "plant medium"
            set color green - 1
            set size 3
      ask raindrops-here [die]
    ]
    if any? pumpkins-here with [shape = "plant medium"] and any? raindrops-here and temperature <= 95 and temperature >= 65 and humidity <= 80 and humidity >= 60 and soil-pH <= 6.8 and soil-pH >= 6.0 [
        set shape "pumpkin"
            set color orange
            set size 3
      ask raindrops-here [die]
      ]
  ]

  ask strawberries [
    if any? strawberries-here with [shape = "plant small"]  and any? raindrops-here and temperature <= 80 and temperature >= 50 and humidity <= 75 and humidity >= 60 and soil-pH <= 6.9 and soil-pH >= 5.5 [
        set shape "plant medium"
            set color green - 1
            set size 3
      ask raindrops-here [die]
    ]
    if any? strawberries-here with [shape = "plant medium"] and any? raindrops-here and temperature <= 80 and temperature >= 50 and humidity <= 75 and humidity >= 60 and soil-pH <= 6.9 and soil-pH >= 5.5 [
        set shape "strawberry"
            set color red
            set size 2
      ask raindrops-here [die]
      setxy pxcor pycor - 1
      ]
  ]
end

to create-rain
  if rain = true [
    create-raindrops (1 + rain-intensity) * 2 [
      set heading 180
      set color blue - 2
      setxy (random 100) + min-pxcor max-pycor
    ]
    ask rays [die]
  ]
  if rain = false [
    ask raindrops [die]
  ]
end

to update-soil
set pcolor scale-color brown soil-pH 20 -15
end

to check-soil
  if soil-pH < 5.0 or soil-pH > 7.0 [
    ask appletrees [die]
    ask apples [die]
  ]
  if soil-pH < 5.5 or soil-pH > 6.5 [
    ask bananatrees [die]
    ask bananas [die]
    ask strawberries [die]
  ]
  if soil-pH < 5.5 or soil-pH > 7.5 [
    ask pumpkins [die]
  ]
end

to add-plant ;; handles user touch input for apple trees, banana trees, pumpkins, and strawberries
  ;; find a random altitude for the clouds but
  ;; make sure to keep it in the sky area
  let y earth-top + 1

  let x random-xcor
  let id 0

   if plant-type = "Apple Tree"
  [ create-appletrees 1 + random 1 [
            set appletree-id id
            set shape "plant medium"
            set color green - 1
            set size 4
    setxy x y + 1
          ]
    create-apples 1 [
            set apple-id id
            set shape "apple"
            set color red
            set size 0
          setxy x y + 4
          ]
  ]

  if plant-type = "Banana Tree"
      [ create-bananatrees 1 [
            set bananatree-id id
            set shape "plant medium"
            set color green - 1
            set size 4
        setxy x y + 1
        ]
          create-bananas 1 [
            set banana-id id
            set shape "banana"
            set color yellow
            set size 0
          setxy x y + 4
          ]
  ]

        if  plant-type = "Pumpkin"
      [
          create-pumpkins 1 [
            set pumpkin-id id
            set shape "plant small"
            set color green - 1
            set size 3
    setxy x y + 1
          ]

      ]

        if  plant-type = "Strawberry"
      [
          create-strawberries 1 [
            set strawberry-id id
            set shape "plant small"
            set color green - 1
            set size 3
       setxy x y + 1
      ]
  ]

end
@#$#@#$#@
GRAPHICS-WINDOW
254
31
1272
350
-1
-1
10.0
1
10
1
1
1
0
1
1
1
-50
50
-15
15
1
1
1
ticks
30.0

BUTTON
63
58
126
91
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
144
58
207
91
NIL
go\n
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

CHOOSER
675
383
813
428
plant-type
plant-type
"Apple Tree" "Banana Tree" "Pumpkin" "Strawberry"
3

MONITOR
1298
125
1393
170
Banana Trees
count bananas
17
1
11

MONITOR
1298
80
1393
125
Apple Trees
count apples
17
1
11

MONITOR
1298
214
1393
259
Strawberries
count strawberries
17
1
11

MONITOR
1298
169
1393
214
Pumpkins
count pumpkins
17
1
11

BUTTON
843
389
947
422
add plant
add-plant
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
49
114
221
147
temperature
temperature
-50
120
80.0
1
1
NIL
HORIZONTAL

SWITCH
529
390
632
423
rain
rain
0
1
-1000

SLIDER
50
162
222
195
humidity
humidity
0
100
60.0
1
1
%
HORIZONTAL

SLIDER
50
214
222
247
sun-brightness
sun-brightness
0
5
2.0
.2
1
NIL
HORIZONTAL

SLIDER
51
269
223
302
soil-pH
soil-pH
4
8
6.0
.2
1
NIL
HORIZONTAL

SLIDER
488
448
660
481
rain-intensity
rain-intensity
.2
2
1.0
.2
1
NIL
HORIZONTAL

PLOT
1291
292
1559
442
Fully Grown Plants
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Apple Trees" 1.0 0 -5298144 true "" "plot count appletrees with [shape = \"tree\"]"
"Banana Trees" 1.0 0 -4079321 true "" "plot count bananatrees with [shape = \"tree\"]"
"Pumpkins" 1.0 0 -955883 true "" "plot count pumpkins with [shape = \"pumpkin\"]"
"Strawberries" 1.0 0 -1604481 true "" "plot count strawberries with [shape = \"strawberry\"]"

@#$#@#$#@
## WHAT IS IT?

The model shows how plants react differently to conditions in both the environment (temperature for example) and conditions that can be controlled (such as soil).

## HOW IT WORKS

Each of the agents involved react differently to conditions in the environment. Some plants such as banana trees will grow better in warmer conditions whereas apple trees will grow better in cooler conditions. The goal is to help gardeners and farmers plan out what types of plants will be most suited to the environment that they live in for the best growth.

## HOW TO USE IT

Use the setup button first to create the environment. This will get rid of any agents in the current model so make sure that you only click this if you are sure about resetting it. The temperature, humidity, sun-brightness, and soil-pH sliders can be adjusted to provide the conditions for growth before adding plants.

Rain can be toggled on or off, and will help a plant to grow if the other conditions are suited for it as well. If the rain is on, you can change the intensity of the rain which will affect the amount of rain that will fall and thus make it more likely that it will come in contact with the plants.

There is a selection of four different plants from the plant type chooser. Use the drop down arrow to select a type to plant and click the add plant button to place it in a random location on the ground.

Shown on the right are the total number of plants of each type that are alive, whether partially or fully grown. The chart will show how many of a plant has been fully grown and is ready for harvest in the environment.

Once the agents are setup, the go button can be clicked to start the sunlight or rain's interaction with the plants.

## THINGS TO NOTICE

Notice how the brightness of the sun and rain intensity causes the plants to grow quicker. 

## THINGS TO TRY

Try changing the sliders for temperature, humidity, and soil-pH while the model is running. Notice which plants survive and which ones do not at the given conditions.

## EXTENDING THE MODEL

You can add a way that certain plants will grow better when near other plants of the same kind by checking their coordinates and changing the growth conditions based on proximity from similar plants.

You can also make it so the plant has a specified chance of growing whenever the sunlight or rain hits it.

## NETLOGO FEATURES

Blue lines were used to simulate drops of rain.

All sun rays and raindrops will die when they hit the ground level.

## RELATED MODELS

Climate Change

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

apple
false
0
Polygon -7500403 true true 33 58 0 150 30 240 105 285 135 285 150 270 165 285 195 285 255 255 300 150 268 62 226 43 194 36 148 32 105 35
Line -16777216 false 106 55 151 62
Line -16777216 false 157 62 209 57
Polygon -6459832 true false 152 62 158 62 160 46 156 30 147 18 132 26 142 35 148 46
Polygon -16777216 false false 132 25 144 38 147 48 151 62 158 63 159 47 155 30 147 18

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

banana
false
0
Polygon -7500403 false true 25 78 29 86 30 95 27 103 17 122 12 151 18 181 39 211 61 234 96 247 155 259 203 257 243 245 275 229 288 205 284 192 260 188 249 187 214 187 188 188 181 189 144 189 122 183 107 175 89 158 69 126 56 95 50 83 38 68
Polygon -7500403 true true 39 69 26 77 30 88 29 103 17 124 12 152 18 179 34 205 60 233 99 249 155 260 196 259 237 248 272 230 289 205 284 194 264 190 244 188 221 188 185 191 170 191 145 190 123 186 108 178 87 157 68 126 59 103 52 88
Line -16777216 false 54 169 81 195
Line -16777216 false 75 193 82 199
Line -16777216 false 99 211 118 217
Line -16777216 false 241 211 254 210
Line -16777216 false 261 224 276 214
Polygon -16777216 true false 283 196 273 204 287 208
Polygon -16777216 true false 36 114 34 129 40 136
Polygon -16777216 true false 46 146 53 161 53 152
Line -16777216 false 65 132 82 162
Line -16777216 false 156 250 199 250
Polygon -16777216 true false 26 77 30 90 50 85 39 69

boat
false
0
Polygon -1 true false 63 162 90 207 223 207 290 162
Rectangle -6459832 true false 150 32 157 162
Polygon -13345367 true false 150 34 131 49 145 47 147 48 149 49
Polygon -7500403 true true 158 33 230 157 182 150 169 151 157 156
Polygon -7500403 true true 149 55 88 143 103 139 111 136 117 139 126 145 130 147 139 147 146 146 149 55

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

plant medium
false
0
Rectangle -7500403 true true 135 165 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 165 120 120 150 90 180 120 165 165

plant small
false
0
Rectangle -7500403 true true 135 240 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 240 120 195 150 165 180 195 165 240

pumpkin
false
0
Polygon -7500403 false true 148 30 107 33 74 44 33 58 15 105 0 150 30 240 105 285 135 285 150 270 165 285 195 285 255 255 300 150 268 62 225 43 196 36
Polygon -7500403 true true 33 58 0 150 30 240 105 285 135 285 150 270 165 285 195 285 255 255 300 150 268 62 226 43 194 36 148 32 105 35
Polygon -16777216 false false 108 40 75 57 42 101 32 177 79 253 124 285 133 285 147 268 122 222 103 176 107 131 122 86 140 52 154 42 193 66 204 101 216 158 212 209 188 256 164 278 163 283 196 285 234 255 257 199 268 137 251 84 229 52 191 41 163 38 151 41
Polygon -6459832 true false 133 50 171 50 167 32 155 15 146 2 117 10 126 23 130 33
Polygon -16777216 false false 117 10 127 26 129 35 132 49 170 49 168 32 154 14 145 1

ray
true
0
Line -7500403 true 150 0 150 315
Line -7500403 true 120 255 150 225
Line -7500403 true 150 225 180 255
Line -7500403 true 120 165 150 135
Line -7500403 true 120 75 150 45
Line -7500403 true 150 135 180 165
Line -7500403 true 150 45 180 75

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

strawberry
false
0
Polygon -7500403 false true 149 47 103 36 72 45 58 62 37 88 35 114 34 141 84 243 122 290 151 280 162 288 194 287 239 227 284 122 267 64 224 45 194 38
Polygon -7500403 true true 72 47 38 88 34 139 85 245 122 289 150 281 164 288 194 288 239 228 284 123 267 65 225 46 193 39 149 48 104 38
Polygon -10899396 true false 136 62 91 62 136 77 136 92 151 122 166 107 166 77 196 92 241 92 226 77 196 62 226 62 241 47 166 57 136 32
Polygon -16777216 false false 135 62 90 62 135 75 135 90 150 120 166 107 165 75 196 92 240 92 225 75 195 61 226 62 239 47 165 56 135 30
Line -16777216 false 105 120 90 135
Line -16777216 false 75 120 90 135
Line -16777216 false 75 150 60 165
Line -16777216 false 45 150 60 165
Line -16777216 false 90 180 105 195
Line -16777216 false 120 180 105 195
Line -16777216 false 120 225 105 240
Line -16777216 false 90 225 105 240
Line -16777216 false 120 255 135 270
Line -16777216 false 120 135 135 150
Line -16777216 false 135 210 150 225
Line -16777216 false 165 180 180 195

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.2.2
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
