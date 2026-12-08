KAITEST ; Pure helper regression checks, run only in disposable environment
 NEW FAIL,R,REQ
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
 SET REQ("hdr","user-agent")="Mozilla/5.0 (Mobile; rv:48.0) Gecko/48.0 Firefox/48.0 KAIOS/2.5"
 DO ASSERT($$VIEW^KAIAPP(.REQ,"")="phone","KaiOS routing",.FAIL)
 DO ASSERT($$VIEW^KAIAPP(.REQ,"desktop")="desktop","manual desktop",.FAIL)
 SET REQ("hdr","user-agent")="Mozilla/5.0 Chrome/150"
 DO ASSERT($$VIEW^KAIAPP(.REQ,"")="desktop","desktop routing",.FAIL)
 DO ASSERT($$VIEW^KAIAPP(.REQ,"phone")="phone","manual phone",.FAIL)
 DO ASSERT($$SIZE^KAIFILE(1024)="1.0 KB","size KB",.FAIL)
 DO ASSERT($$SIZE^KAIFILE(1048576)="1.0 MB","size MB",.FAIL)
 DO ASSERT($$URL^KAIFILE("My Song.mp3")="My%20Song.mp3","download filename",.FAIL)
 IF FAIL WRITE FAIL," failed",! ZHALT 1
 WRITE "Helper tests passed",!
 QUIT
ASSERT(OK,MSG,FAIL)
 IF 'OK SET FAIL=FAIL+1 WRITE "FAIL: ",MSG,!
 QUIT
