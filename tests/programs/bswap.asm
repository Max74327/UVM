; Initialize source value

load 0x102, 100

; Initialize destination pointers

load 200, 10
load 201, 11

; Reverse byte order

bswap 10, 100

; Reverse byte order again

bswap 11, 200
