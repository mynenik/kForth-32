\ zeta-roots.4th
\
\ Find the first 10 roots of the Riemann Zeta function
\ along the critical line, s = 1/2 + i t
\
\ K. Myneni, krishna.myneni@ccreweb.org
\ Last revised: 2026-12-05
\
\ Notes:
\
\ 1. Algorithm:
\    a) Find intervals of zero crossings of Re{ Zeta(s) }.
\    b) Find intervals of zero crossings of Im{ Zeta(s) }.
\    c) Find common zero crossing intervals for both
\       Re{Zeta} and Im{Zeta}.
\    d) Compute the roots within the common intervals.
\    e) Keep only roots of Re{ Zeta(s) } and Im{ Zeta(s) }
\       which are the same to within a given tolerance.
\    
\ 2. Find the roots of the real functions, Re{ Zeta(s) }
\    and Im{ Zeta(s) } using FSL algorithm #7, regfalsi.4th.
\
\ 3. The interval width passed to the main word ZETA-ROOTS
\    must be chosen carefully. This parameter controls the
\    number of intervals used over the range of 't' along
\    the critical line, and it should be small enough to
\    bracket each root separately. I found a width of 0.1 
\    was sufficient for the first ten roots.
\
\ 4. The present zzeta.4th (v1.1) code blows up past
\    t = 53. At most, 11 roots may be found by extending
\    the range of t.
\
\ 5. This code demonstrates use of several portable Forth 
\    libraries:
\      a) use of FSL integer, floating point, and 
\         complex arrays and matrices,
\      b) use of both static ALLOTment and dynamic
\         ALLOCATEion of matrices,
\      c) utility of the IEEE 754 word FSIGNBIT for
\         finding zero crossings,
\      d) use of the floating point output word F.N.
\
\ 6. Runs under kForth-64/32/Win32 using the files
\    INCLUDEd below.

include ans-words
include fdotn
include modules
include ieee-754
include fsl/fsl-util
include fsl/dynmem
include fsl/regfalsi
include fsl/complex
include fsl/extras/zzeta  ( v1.1 )

100 constant MAX_ROOTS

fvariable t_start
fvariable t_end
fvariable dt  \ interval width for bracketing a zero crossing

variable nIntervals
FLOAT dmatrix Intervals{{

\ Example: 1e 50e 0.1e setup-intervals

: setup-intervals ( F: t_start t_end  width -- )
    dt f! t_end f! t_start f!
    t_end f@ t_start f@ f- dt f@ f/ ftrunc>s 1+ nIntervals !
    \ Allocate intervals matrix and fill
    & Intervals{{ nIntervals @ 2 }}malloc
    malloc-fail? abort" malloc failed for Intervals matrix!"
    t_start f@ Intervals{{ 0 0 }} f!
    t_start f@ dt f@ f+ Intervals{{ 0 1 }} f!
    nIntervals @ 1 ?DO
      Intervals{{ I 1- 1 }} f@ 
      fdup Intervals{{ I 0 }} f!
      dt f@ f+ Intervals{{ I 1 }} f!
    LOOP
;

COMPLEX dmatrix zetaPairs{{    \ pairs of zeta values at interval boundaries

: setup-zetapairs ( -- )
    \ Allocate zeta pairs matrix 
    & zetaPairs{{ nIntervals @ 2 }}malloc
    malloc-fail? abort" malloc failed for zeta matrix!"

    \ Compute pairs of zeta at interval boundaries
    0.5e Intervals{{ 0 0 }} f@ zzeta  zetaPairs{{ 0 0 }} z!
    0.5e Intervals{{ 0 1 }} f@ zzeta  zetaPairs{{ 0 1 }} z!

    nIntervals @ 1 ?DO
      zetaPairs{{ I 1- 1 }} z@ zetaPairs{{ I 0 }} z!
      0.5e Intervals{{ I 1 }} f@ zzeta  zetaPairs{{ I 1 }} z!
    LOOP ;

\ Check each interval for zero crossings, and store the
\ interval numbers which have zero crossings for real and imag parts

\ Number of zero crossings for real and imag parts
variable nzx_re
variable nzx_im
MAX_ROOTS INTEGER array zx_re{
MAX_ROOTS INTEGER array zx_im{

: find-zx ( -- )
    0 nzx_re !  0 nzx_im !
    nIntervals @ 0 DO
      \ Check for zero crossing in real part
      zetaPairs{{ I 0 }} z@ real fsignbit 
      zetaPairs{{ I 1 }} z@ real fsignbit
      <> IF  \ zx found
        I zx_re{ nzx_re @ } !  \ save interval number for zero crossing
        1 nzx_re +!
      THEN
       \ Check for zero crossing in imaginary part
      zetaPairs{{ I 0 }} z@ imag fsignbit
      zetaPairs{{ I 1 }} z@ imag fsignbit
      <> IF  \ zx found
        I zx_im{ nzx_im @ } !
        1 nzx_im +!
      THEN
    LOOP
;

\ Find candidate intervals for roots, which are those
\ zero crossing intervals common to both real and imaginary 
\ parts of the zeta function.
MAX_ROOTS INTEGER array Candidates{
variable nCandidates
0 ptr p1{
0 ptr p2{
0 value m1
0 value m2

: find-candidates ( -- )
    0 nCandidates !
    nzx_re @ nzx_im @ < IF 
      nzx_re @  nzx_im @  zx_re{  zx_im{
    ELSE 
      nzx_im @  nzx_re @  zx_im{  zx_re{
    THEN
    to p2{ to p1{ to m2 to m1
    m1 0 ?DO
      p1{ I } @
      m2 0 ?DO
        p2{ I } @ over = IF
          dup Candidates{ nCandidates @ } !
          1 nCandidates +!
          LEAVE
        THEN
      LOOP
      DROP
     LOOP
;


: ReZeta_c ( F: t -- Re{ zeta[0.5 + i t] } )
     0.5e fswap zzeta real ;

: ImZeta_c ( F: t -- Im{ zeta[0.5 + i t] } )
     0.5e fswap zzeta imag ;

variable nRoots
fvariable t1
fvariable t2
0 value idx
MAX_ROOTS COMPLEX array zRoots{

: find-roots ( -- )
    0 nRoots !
    nCandidates @ 0 DO
      Candidates{ I } @ to idx
      Intervals{{ idx 0 }} f@ t1 f!
      Intervals{{ idx 1 }} f@ t2 f!
      use( ReZeta_c t1 f@ t2 f@ 1e-6 )root
      use( ImZeta_c t1 f@ t2 f@ 1e-6 )root
      f2dup f- fabs 1e-6 f< IF
        fdrop 0.5e fswap zRoots{ nRoots @ } z!
        1 nRoots +!
      ELSE
        f2drop
      THEN
    LOOP
;

: print-roots ( -- )
    nRoots @ 0 ?DO
      I 1+ 4 .r 2 spaces zRoots{ I } z@ imag
      ." 1/2  +  i " 14 f.n cr
    LOOP
;
    
: zeta-roots ( F: t1 t2 dt -- )
    setup-intervals
    setup-zetapairs
    find-zx
    find-candidates
    find-roots
;

: cleanup ( -- )
    & Intervals{{ }}free
    & zetaPairs{{ }}free    
;

cr
cr .( Finding zeta function roots between t = 1 and 50 )
cr .( '1.0e0 50.0e0 0.1e zeta-roots' )
1.0e0 50.0e0 0.1e zeta-roots
cr nRoots @ 4 .R space .( roots found:)
cr .( 'print-roots')
cr
print-roots

