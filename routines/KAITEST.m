KAITEST ; Pure helper regression checks, run only in disposable environment
 NEW FAIL,R
 SET FAIL=0
 DO ASSERT($$NAME^KAIFILE("Song 01.mp3"),"filename",.FAIL)
 DO ASSERT('$$NAME^KAIFILE("../x"),"traversal",.FAIL)
 DO ASSERT('$$NAME^KAIFILE("$$RUN^BAD"),"lambda",.FAIL)
 DO ASSERT('$$NAME^KAIFILE("a"_$CHAR(13)_"b"),"CR",.FAIL)
 DO ASSERT('$$ID^KAIFILE("01"),"noncanonical id",.FAIL)
 DO ASSERT($$ID^KAIFILE("12"),"id",.FAIL)
 DO ASSERT($$TYPE^KAIFILE("SONG.MP3")="audio/mpeg","mime",.FAIL)
 DO ASSERT($$URL^KAIFILE("my song")="my%20song","query",.FAIL)
 SET R=$$RANDOM^KAIAUTH()
 DO ASSERT($$HEX^KAIAUTH(R,64),"secure random",.FAIL)
 DO ASSERT($$CODE^KAIAUTH()?8N,"pair format",.FAIL)
 DO ASSERT('$$EQUAL^KAIAUTH("123","124"),"comparison",.FAIL)
 IF FAIL WRITE FAIL," failed",! ZHALT 1
 WRITE "Helper tests passed",!
 QUIT
ASSERT(OK,MSG,FAIL)
 IF 'OK SET FAIL=FAIL+1 WRITE "FAIL: ",MSG,!
 QUIT
