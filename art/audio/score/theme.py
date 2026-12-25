"""The tune. Everything else is made from it. D major with one raised fourth (G sharp) at the top of the second call.
Call: 5 1 2, leap up to 5. The two empty beats after each call belong to the hands: clap clap."""
KEY = 2
#            the call                                 answer, then clap clap              higher call                        the bright note
CALL   = "A4:.5 | D5:1> E5:.5 A5:2= F#5:.5 | E5:1 D5:.5' E5:.75 -:1.25 A4:.5 | D5:1> E5:.5 B5:2= A5:.5 | G#5:1 F#5:.5' E5:.75 -:1.25 A5:.5"
#            down the hill
HILL   = "B5:1.5> A5:.5 G5:.5 A5:.5 B5:1 | A5:1.5> F#5:.5 D5:1.5 D5:.5"
OPEN   = "E5:1> F#5:.5 G5:1 F#5:.5 E5:.5 F#5:.5 | E5:3= -:.5 A4:.5"
CLOSE  = "E5:1> F#5:.5 G5:1 E5:.5 A4:1/ | D5:2.5=> -:1.5"
FIRST  = CALL + " | " + HILL + " | " + OPEN             # 8 bars and a pickup of half a beat; ends open, with the next pickup
SECOND = (CALL + " | " + HILL + " | " + CLOSE)[len("A4:.5 | "):]
WHOLE  = FIRST + " | " + SECOND                         # 16 bars
CH_1   = "D | A/C# | Bm7 | E/G# | G | D/F# | Em7 | Asus A"
CH_2   = "D | A/C# | Bm7 | E/G# | G | D/F# | Em7 A7 | D"
CLAPS  = "................ | ..........X.X... | ................ | ..........X.X..."      # bars 1 to 4: on 3-and and on 4
# the second tune: the minor side, sung low
SONG   = ("F#4:1.5 B4:2_ C#5:.5 | D5:1.5 C#5:.5 B4:1 A4:1 | B4:1.5 G4:2_ A4:.5 | B4:1 C#5:1 A4:2= |"
          "F#4:1.5 B4:2_ C#5:.5 | D5:1.5 E5:.5_ F#5:2= | G5:1.5 F#5:.5 E5:1 D5:1 | C#5:1.5 A#4:.5 C#5:2=")
SONG_2 = ("B4:1 D5:1 G5:1.5> F#5:.5 | E5:1.5 C#5:.5 A4:1.5 A4:.5 | A4:1 C#5:1 F#5:1.5> E5:.5 | D5:3= -:1 |"
          "B4:1 D5:1 G5:1.5> A5:.5 | G#5:1.5> F#5:.5 E5:2= | E5:1' E5:.5' F#5:.5' G5:1> -:1 | E5:.5' -:.5 E5:.5' -:.5 A5:1>\\ -:1")
CH_S1  = "Bm7 | G | Em7 | A | Bm7 | G | Em7 | F#7"
CH_S2  = "G | A | F#m7 | Bm7 | G | E/G# | A7sus | A7"
# the swagger: low brass, flat seventh
RIFF   = "D3:.5'> D3:.5' -:.5 F#3:.5' G3:.5 A3:.5> -:1 | C4:.5> B3:.5' A3:.5 G3:.5' A3:1> -:1"
CH_R   = "D | C G"
