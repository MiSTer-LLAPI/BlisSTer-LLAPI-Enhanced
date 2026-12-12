# Controller Lab 1.3 development: stick diagnostic timing closure

Baseline: 37322ace23be9fe031aaf3376839989429840110, Actions run
48986437431 / attempt 1 / FPGA artifact 16624875656. Quartus 20.1.1
build 720. Fit successful (40482/41910 ALMs; 4189/4191 LABs;
4934400/5662720 memory bits; 499/553 RAM blocks; 38/112 DSP blocks).
Timing gate rejected: worst setup -8.403 ns, TNS -2646.134 ns
(slow -40C); slow 100C setup -8.308 ns, TNS -2714.554 ns.
Other clock/category TNS values zero in the 132 original STA summary rows.
No accepted RBF. Both worst paths are from hps_io cfg[1] through
profile/axis selection, absolute value, multiply/add and extrema logic
to stick_test min_radius_sq[12] on P1.

The new pipeline captures the same raw axes on the original sample edge,
then computes absolute axes, squared radius/sector, updates the peak and
scans all eight visited sector peaks serially. Commit the coverage and
min/max outputs together within 11 clocks (220 ns at 50 MHz); neutral
drift is committed within two clocks. State/arming, sample cadence (1 ms),
radius threshold, tie/sector definitions, min/max semantics and reset/
invalidation priorities remain unchanged. Pausing prevents new samples
without discarding a sample already accepted. No measurement-rate change,
clock/SDC exceptions or driver changes. For sample intervals below 16
clocks the previous implementation is retained unchanged except module
name. The production interval is 50000 clocks.

The differential test compares against that previous implementation at
every settled cycle, checks immediate state equivalence, exhausts all
65536 input pairs, changes live input after the sample edge, checks
bounded completion and prevents pipeline overlap. Directed and randomized
cancel/pause/config/type/valid/rearm scenarios plus actual 50000-clock
interval. Run through tests/run.sh (both intervals). The deliberate
sub-microsecond output latency is not strict same-cycle equivalence.
No claims of positive timing or lower fitted resource use until a new
full Quartus result is independently verified. No publication/installation
or changes to the SNAC Rumble probe.
