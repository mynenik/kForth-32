(
 * LANGUAGE    : ANS Forth with extensions
 * PROJECT     : Forth Environments
 * DESCRIPTION : The Riemann Zeta function [real and complex]
 * CATEGORY    : Special functions
 * AUTHOR      : Marcel Hendrix
 * REVISED     : April 29, 2012, Marcel Hendrix
)
\ Further Revisions:
\  2012-05-02 K. Myneni, ported for FSL compatibility and
\              double precision calculation.
\  2026-12-03 K. Myneni, change Zc{ FLOAT array name to dk{;
\              use variable number of terms in dk{, depending on
\              |Im{s}| for the complex calculation ZZETA;
\              added test code for points on the critical line.
\ Provides:
\
\   ZETA  ( F: r1 -- r2 ) \ real zeta function for real arg, sigma > 1
\   ZZETA ( F: z1 -- z2 ) \ complex zeta function for complex arg s = sigma + i*t
\
\ Requires:
\
\   modules.x
\   fsl/fsl-util.x
\   fsl/dynmem.x
\   fsl/complex.x
\   ttester.x  ( to execute test code )
\
\ References:
\  1. P. Borwein, 'An Efficient Algorithm for the 
\     Riemann Zeta Function,' Canadian Mathematical 
\     Society, Conference Proceedings, 1991.
\
\  2. X. Gourdon and P. Sebah, 'Numerical evaluation of the 
\     Riemann Zeta-function,' web-published article, 23 July 2003.
\
\  Notes:
\
\  1. Borwein's algorithm 2:
\
\              k
\            .--- (n+i-1)! * 4^i
\  d_k = n *  >   ---------------
\            '--- (n-i)! * (2*i)!
\             i=0
\
\                                n-1
\                 -1           .---- (-1)^k (d_k - d_n)
\  Zeta(s) = --------------- *  >    ------------------
\            d_n*(1-2^(1-s))   '----      (k+1)^s
\                                k=0
\
\  2. Special points on the Riemann Zeta function include,
\     s = 0 + i*0 : a limit is formally needed (see Wikipedia)
\     s = 1.0 + i*0 : Zeta(s) -> -infinity
\     s = 0.5 + i*t : 'critical line' in the complex plane, on
\                      which the 'non-trivial' roots are found
\                      (see Riemann Hypothesis).

cr .( Riemann Zeta Function    Version 1.1 MHX,KM )

Begin-Module

BASE @ DECIMAL

[UNDEFINED] f2^  [IF] : f2^  ( F: x -- r ) 2e fswap f** ; [THEN]
[UNDEFINED] f2*  [IF] : f2*  ( F: x -- r ) 2e f* ; [THEN]

16 value N_valid_digits 
N_valid_digits 14 10 */ value N

fvariable x
fvariable y
fvariable z

Public:
N 256 + float   array dk{

: Compute_dk ( -- )
    1.0e x f!
    1.0e y f!
    1.0e z f!
    N 1+ 0 DO  
      x f@ dk{ I } f!
       N I - s>f  N I + s>f f* 4.0e f* y f@ f* fdup y f!
       I 2* 1+ s>f  I 2* 2+ s>f f*  z f@ f* fdup z f!
       ( y z ) f/ x f@ f+ x f!
    LOOP ;
Compute_dk

\ ZETA is valid for x > 1 (there is a pole at x=1)
: zeta ( F: x -- z )
    N_valid_digits 14 10 */ to N
    x f!
    0.0e
    0 N 1- ?DO
       dk{ N } f@  dk{ I } f@ f-
       I 1+ s>f x f@ f**  f/ fswap f-
    -1 +LOOP
    ( sum) 
    dk{ N } f@ f/ x f@ fnegate f2^ f2* 1.0e fswap f-  f/
;

zvariable zx

: zzeta ( F: zs -- zzeta )
   fdup f>d d>s abs N_valid_digits 14 10 */ + 255 min to N
\ ." N = " N . cr
   zx z!
   Compute_dk
   0e 0e
   0 N 1- ?DO
      dk{ N } f@  dk{ I } f@  f-  0e
      I 1+ s>f  0e zx z@
      z^
      z/ zswap z-
   -1 +LOOP
   ( sum) dk{ N } f@ z/f  
   2e 0e zx z@ znegate
   z^
   2e z*f  1e 0e zswap z- z/ 
;

BASE !
End-Module

test-code? [IF]
[UNDEFINED] T{ [IF]
include ttester
[THEN]
BASE @
DECIMAL

1e-256 abs-near f!
2e-16  rel-near f!   
set-near

\ 60-digit reference values computed by Marcel Hendrix
\ using MPFR/MPC version of zzeta.

1e 0e f/ fconstant +inf
cr
TESTING ZETA (1 <= Re{s} <= 20, Im{s} = 0 implied)
t{  1e zeta  ->  +inf  r}t
t{  2e zeta  ->  1.6449340668482264364724151666460251892190e r}t
t{  3e zeta  ->  1.2020569031595942853997381615114499907651e r}t
t{  4e zeta  ->  1.0823232337111381915160036965411679027749e r}t
t{  5e zeta  ->  1.0369277551433699263313654864570341680573e r}t
t{  6e zeta  ->  1.0173430619844491397145179297909205279018e r}t
t{  7e zeta  ->  1.0083492773819228268397975498497967595993e r}t
t{  8e zeta  ->  1.0040773561979443393786852385086524652574e r}t
t{  9e zeta  ->  1.0020083928260822144178527692324120604826e r}t
t{ 10e zeta  ->  1.0009945751278180853371459589003190170015e r}t
t{ 11e zeta  ->  1.0004941886041194645587022825264699364626e r}t
t{ 12e zeta  ->  1.0002460865533080482986379980477396709530e r}t
t{ 13e zeta  ->  1.0001227133475784891467518365263573957058e r}t
t{ 14e zeta  ->  1.0000612481350587048292585451051353337383e r}t
t{ 15e zeta  ->  1.0000305882363070204935517285106450625779e r}t
t{ 16e zeta  ->  1.0000152822594086518717325714876367220132e r}t
t{ 17e zeta  ->  1.0000076371976378997622736002935630292028e r}t
t{ 18e zeta  ->  1.0000038172932649998398564616446219397200e r}t
t{ 19e zeta  ->  1.0000019082127165539389256569577951013428e r}t
t{ 20e zeta  ->  1.0000009539620338727961131520386834493354e r}t

TESTING ZZETA (2 <= Re{s} <= 20, Im{s} = 0)
t{  2e 0e zzeta  -> 1.6449340668482264364724151666460251892189e0 0e rr}t
t{  3e 0e zzeta  -> 1.2020569031595942853997381615114499907649e0 0e rr}t
t{  4e 0e zzeta  -> 1.0823232337111381915160036965411679027747e0 0e rr}t
t{  5e 0e zzeta  -> 1.0369277551433699263313654864570341680570e0 0e rr}t
t{  6e 0e zzeta  -> 1.0173430619844491397145179297909205279018e0 0e rr}t
t{  7e 0e zzeta  -> 1.0083492773819228268397975498497967595998e0 0e rr}t
t{  8e 0e zzeta  -> 1.0040773561979443393786852385086524652589e0 0e rr}t
t{  9e 0e zzeta  -> 1.0020083928260822144178527692324120604856e0 0e rr}t
t{ 10e 0e zzeta  -> 1.0009945751278180853371459589003190170060e0 0e rr}t
t{ 11e 0e zzeta  -> 1.0004941886041194645587022825264699364686e0 0e rr}t
t{ 12e 0e zzeta  -> 1.0002460865533080482986379980477396709604e0 0e rr}t
t{ 13e 0e zzeta  -> 1.0001227133475784891467518365263573957142e0 0e rr}t
t{ 14e 0e zzeta  -> 1.0000612481350587048292585451051353337474e0 0e rr}t
t{ 15e 0e zzeta  -> 1.0000305882363070204935517285106450625876e0 0e rr}t
t{ 16e 0e zzeta  -> 1.0000152822594086518717325714876367220232e0 0e rr}t
t{ 17e 0e zzeta  -> 1.0000076371976378997622736002935630292130e0 0e rr}t
t{ 18e 0e zzeta  -> 1.0000038172932649998398564616446219397304e0 0e rr}t
t{ 19e 0e zzeta  -> 1.0000019082127165539389256569577951013532e0 0e rr}t
t{ 20e 0e zzeta  -> 1.0000009539620338727961131520386834493459e0 0e rr}t

\ Test points off of the real axis, along the critical line.
\ 32-digit reference values were computed using Wolfram Alpha.
5e-15 abs-near f!
8e-15 rel-near f!
set-near

TESTING ZZETA (Re{s} = 1/2, 0 <= Im{s} <= 40)
t{ 0.5e0  0.0e     zzeta -> -1.4603545088095868128894991525153e0 
                             0.0e0 rr}t
t{ 0.5e0  0.125e0  zzeta -> -1.3426421335466310258058448505398e0 
                            -0.4609179256197903857972405279153e0 rr}t
t{ 0.5e0  0.25e0   zzeta -> -1.06009291569570502357591731844498e0
                            -0.78065292187264661865936184988302e0 rr}t
t{ 0.5e0  0.375e0  zzeta -> -0.73976469567777445088031601714934e0
                            -0.93096325430469182115428645774633e0 rr}t
t{ 0.5e0  0.5e0    zzeta -> -0.45930289034601817289557327294874e0 
                            -0.96125428450587909333799700032888e0 rr}t
t{ 0.5e0  0.625e0  zzeta -> -0.23919299859739691572378910010509e0
                            -0.92712942212746235739019936817952e0 rr}t
t{ 0.5e0  0.750e0  zzeta -> -0.07335324405394421936907502896517e0
                            -0.86483005263542617797465771038046e0 rr}t
t{ 0.5e0  0.875e0  zzeta ->  0.05060276982336065885712241770379e0
                            -0.79348696624722972395541465376402e0 rr}t
t{ 0.5e0  1.0e0    zzeta ->  0.14393642707718906032438966648372e0 
                            -0.72209974353167308912617513458032e0 rr}t
t{ 0.5e0  1.25e0   zzeta ->  0.27058783632393921566865296543703e0
                            -0.59190156057924248306014120957212e0 rr}t
t{ 0.5e0  1.50e0   zzeta ->  0.34962092944033246457276634144107e0
                            -0.48214816133177604945209602070837e0 rr}t
t{ 0.5e0  1.75e0   zzeta ->  0.40256723291620351193623504613362e0
                            -0.39006592000484843655566752875841e0 rr}t
t{ 0.5e0  2.0e0    zzeta ->  0.44054565034082944048647982229389e0
                            -0.31164633843573972511621656745723e0 rr}t
t{ 0.5e0  2.5e0    zzeta ->  0.49337213306818546912257422620823e0
                            -0.18318771338486307695922525939047e0 rr}t
t{ 0.5e0  3.0e0    zzeta ->  0.53273667097423288392338412168112e0
                            -0.07889651342583338265620508690597e0 rr}t
t{ 0.5e0  3.5e0    zzeta ->  0.56877141825016926901210614106442e0 
                             0.01084562459254490452097723635403e0 rr}t
t{ 0.5e0  4.0e0    zzeta ->  0.60678376452243726922252380096327e0
                             0.09111213997251502978891659471809e0 rr}t
t{ 0.5e0  4.5e0    zzeta ->  0.65024562227125028968710720686554e0
                             0.16431286187978004484726438435509e0 rr}t
t{ 0.5e0  5.0e0    zzeta ->  0.70181237116568663003772977984063e0
                             0.23103800839141992679146735297506e0 rr}t
t{ 0.5e0  6.0e0    zzeta ->  0.83722380806687951939208537911437e0
                             0.34021839694376641529294062992431e0 rr}t
t{ 0.5e0  7.0e0    zzeta ->  1.02143423143952870653595854855954e0
                             0.39618949777283299453338379780886e0 rr}t
t{ 0.5e0  8.0e0    zzeta ->  1.24161510558681857832223792692669e0
                             0.36004758838723228549221582765625e0 rr}t
t{ 0.5e0  9.0e0    zzeta ->  1.4476424519337558111095882754040e0
                             0.1918030127626654054880267229468e0 rr}t
t{ 0.5e0 10.0e0    zzeta ->  1.5448952202967527669214958880760e0
                            -0.1153364652712733754365914435661e0 rr}t
t{ 0.5e0 15.0e0    zzeta ->  0.14710990704334914057291713444643e0
                             0.70475224164321187914654870753841e0 rr}t
t{ 0.5e0 20.0e0    zzeta ->  0.42991386043784337215773967062450e0
                            -1.06429144308058911272739519306894e0 rr}t
t{ 0.5e0 30.0e0    zzeta -> -0.12064228759004369991402114731202e0
                            -0.58369121476370628875763582566426e0 rr}t
t{ 0.5e0 40.0e0    zzeta ->  0.79304495256192867196489258889794e0
                            -1.04127461465106502005189059539106e0 rr}t

BASE !
[THEN]

