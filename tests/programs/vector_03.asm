; Initialize vector with hexadecimal values

load 0x123, 100
load 0x456, 101
load 0x789, 102
load 0x101, 103
load 0x202, 104
load 0x303, 105
load 0x404, 106
load 0x505, 107
load 0x606, 108
load 0x707, 109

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
