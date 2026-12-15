; Initialize vector with boundary values

load 0, 100
load 1, 101
load 255, 102
load 256, 103
load 257, 104
load 258, 105
load 511, 106
load 512, 107
load 1024, 108
load 2047, 109

; Initialize pointers

load 100, 10
load 101, 11
load 102, 12
load 103, 13
load 104, 14
load 105, 15
load 106, 16
load 107, 17
load 108, 18
load 109, 19

; Apply bswap in place

bswap 10, 100
bswap 11, 101
bswap 12, 102
bswap 13, 103
bswap 14, 104
bswap 15, 105
bswap 16, 106
bswap 17, 107
bswap 18, 108
bswap 19, 109
