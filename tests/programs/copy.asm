; Initialize source array

load 11, 100
load 22, 101
load 33, 102
load 44, 103
load 55, 104

; Initialize source pointers

load 100, 10
load 101, 11
load 102, 12
load 103, 13
load 104, 14

; Initialize destination base pointer

load 200, 20

; Copy array using a temporary cell

read 30, 10
write 30, 0, 20

read 30, 11
write 30, 1, 20

read 30, 12
write 30, 2, 20

read 30, 13
write 30, 3, 20

read 30, 14
write 30, 4, 20
