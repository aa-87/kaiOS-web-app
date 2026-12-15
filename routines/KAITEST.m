KAITEST ; Pure helper regression checks, run only in disposable environment
 NEW FAIL,R,REQ,S,T,U,A,B,D,L,C,E
 SET FAIL=0
 DO ASSERT($$READY^KAIACCT(),"crypto self-test",.FAIL)
 SET R=$$REPEAT^MIOSHA256("0123456789abcdef",4)
 DO ASSERT($$HASH^KAIACCT("a long password 123",R)="49c5d3d11f3bb4b88e45d82d0953058e7add18ea78a3b002af60b8b7a30e708b","MIOOS salted SHA256 vector",.FAIL)
 DO ASSERT($$HASH^KAIACCT("a long password 123","bad")="","invalid salt rejected",.FAIL)
 DO ASSERT($$DERIVE^KAIPBKDF("password","salt",2)="ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43","legacy PBKDF2 short vector",.FAIL)
 IF FAIL ZHALT 1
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
 ; Public browser origin may differ from the proxy's upstream Host header.
 KILL REQ
 SET REQ("hdr","host")="127.0.0.1:9080",REQ("hdr","origin")="null",REQ("hdr","sec-fetch-site")="same-origin"
 DO ASSERT($$SAME^KAIACCT(.REQ),"same-origin null referrer",.FAIL)
 SET REQ("hdr","origin")="https://pocket.example"
 DO ASSERT($$SAME^KAIACCT(.REQ),"same-origin behind proxy",.FAIL)
 SET REQ("hdr","sec-fetch-site")="cross-site"
 DO ASSERT('$$SAME^KAIACCT(.REQ),"cross-site request rejected",.FAIL)
 SET REQ("hdr","sec-fetch-site")="same-site"
 DO ASSERT('$$SAME^KAIACCT(.REQ),"cross-origin sibling rejected",.FAIL)
 KILL REQ("hdr","sec-fetch-site")
 SET REQ("hdr","host")="pocket.example"
 DO ASSERT($$SAME^KAIACCT(.REQ),"legacy matching origin",.FAIL)
 SET REQ("hdr","origin")="https://other.example"
 DO ASSERT('$$SAME^KAIACCT(.REQ),"legacy foreign origin rejected",.FAIL)
 SET REQ("hdr","origin")="null"
 DO ASSERT('$$SAME^KAIACCT(.REQ),"unverified opaque origin rejected",.FAIL)
 KILL REQ("hdr","origin")
 DO ASSERT($$SAME^KAIACCT(.REQ),"legacy no origin header",.FAIL)
 KILL REQ
 DO ASSERT($$SIZE^KAIFILE(1024)="1.0 KB","size KB",.FAIL)
 DO ASSERT($$SIZE^KAIFILE(1048576)="1.0 MB","size MB",.FAIL)
 DO ASSERT($$URL^KAIFILE("My Song.mp3")="My%20Song.mp3","download filename",.FAIL)
 ; Session/ticket helper coverage; disposable CI database only.
 SET A="testalice",B="testbob"
 WRITE "Testing MIOOS-style account hashes",!
 DO ASSERT($$CREATE^KAIACCT(A,"a long password 123"),"create alice",.FAIL)
 DO ASSERT($$CREATE^KAIACCT(B,"another password 456"),"create bob",.FAIL)
 DO ASSERT($GET(^KAI2("account",A,"kdf"))="sha256-salt-v1","new account hash method",.FAIL)
 DO ASSERT($$HEX^KAIAUTH($GET(^KAI2("account",A,"salt")),64),"account random salt",.FAIL)
 DO ASSERT($GET(^KAI2("account",A,"salt"))'=$GET(^KAI2("account",B,"salt")),"independent account salts",.FAIL)
 DO ASSERT($GET(^KAI2("account",A,"hash"))=$$HASH^KAIACCT("a long password 123",$GET(^KAI2("account",A,"salt"))),"stored MIOOS digest",.FAIL)
 DO ASSERT($$VERIFY^KAIACCT(A,"a long password 123")=1,"correct password",.FAIL)
 DO ASSERT($$VERIFY^KAIACCT("missinguser","a long password 123")=0,"unknown account",.FAIL)
 SET ^KAI2("account",A,"kdf")="unknown"
 DO ASSERT($$VERIFY^KAIACCT(A,"a long password 123")=0,"unknown hash method rejected",.FAIL)
 SET ^KAI2("account",A,"kdf")="sha256-salt-v1"
 DO ASSERT('$$VERIFY^KAIACCT(A,"another password 456"),"wrong password",.FAIL)
 DO ASSERT('$$CREATE^KAIACCT(A,"another password 456"),"duplicate account",.FAIL)
 SET ^KAI2("lib",A,"meta",1,"name")="Alice.mp3",^KAI2("lib",A,"meta",2,"name")="Alice2.mp3"
 SET ^KAI2("lib",B,"meta",1,"name")="Bob.mp3",^KAI2("lib",B,"meta",3,"name")="Bob3.mp3"
 DO LIST^KAIFILE(.REQ,.D,A)
 DO ASSERT($GET(D("items",1,"name"))="Alice2.mp3","account listing",.FAIL)
 DO ASSERT('$$OWNS^KAIFILE(A,3),"other account file denied",.FAIL)
 SET L=$TRANSLATE($JUSTIFY("",200)," ","a")_".mp3"
 DO ASSERT($$NAME^KAIFILE(L),"long filename",.FAIL)
 DO ASSERT($$NAME^KAIFILE($CHAR(216,167,216,168)_".mp3"),"UTF8 name",.FAIL)
 DO ASSERT('$$NAME^KAIFILE($CHAR(192,128)_".mp3"),"invalid UTF8",.FAIL)
 DO ASSERT($$URL^KAIFILE($CHAR(216,167))="%D8%A7","UTF8 URL",.FAIL)
 LOCK +^KAI2("pair"):2
 IF $TEST DO
 . DO ASSERT($$NEWCODE^KAIAUTH(A,$$NOW^KAIAUTH()),"alice code",.FAIL)
 . DO ASSERT($$NEWCODE^KAIAUTH(B,$$NOW^KAIAUTH()),"bob code",.FAIL)
 . LOCK -^KAI2("pair")
 SET C=$GET(^KAI2("pair",A,"code")),E=$GET(^KAI2("pair",B,"code"))
 DO ASSERT(C'=E,"unique codes",.FAIL)
 SET S=$$REDEEM^KAIAUTH(C)
 DO ASSERT($$ACCOUNT^KAIAUTH(S)=A,"pair account scope",.FAIL)
 DO ASSERT($$REDEEM^KAIAUTH(C)="","single use code",.FAIL)
 DO ASSERT($$ISSUE^KAICOMP(S,3)="","foreign ticket denied",.FAIL)
 DO ASSERT($$VALID^KAICOMP(S),"form session",.FAIL)
 SET REQ("hdr","cookie")="kai_session="_S
 DO ASSERT($$SESSION^KAIAUTH(.REQ)="","form token cannot become cookie session",.FAIL)
 SET T=$$ISSUE^KAICOMP(S,1)
 DO ASSERT($$CHECK^KAICOMP(T,1),"ticket valid",.FAIL)
 DO ASSERT('$$CHECK^KAICOMP(T,2),"ticket file scope",.FAIL)
 SET U=$$ISSUE^KAICOMP(S,2)
 DO ASSERT('$$CHECK^KAICOMP(T,1),"replaced ticket",.FAIL)
 DO ASSERT($$CHECK^KAICOMP(U,2),"new ticket",.FAIL)
 SET ^KAI2("ticket",U,"until")=$$NOW^KAIAUTH()
 DO ASSERT('$$CHECK^KAICOMP(U,2),"expired ticket",.FAIL)
 SET ^KAI2("session",S,"until")=$$NOW^KAIAUTH()
 DO ASSERT('$$VALID^KAICOMP(S),"expired session",.FAIL)
 LOCK +^KAI2("session"):2
 IF $TEST DO REVOKE^KAICOMP(S) LOCK -^KAI2("session")
 KILL ^KAI2("lib",A),^KAI2("lib",B),^KAI2("account",A),^KAI2("account",B),^KAI2("pair",B),^KAI2("code",E)
 IF FAIL WRITE FAIL," failed",! ZHALT 1
 WRITE "Helper tests passed",!
 QUIT
ASSERT(OK,MSG,FAIL)
 IF 'OK SET FAIL=FAIL+1 WRITE "FAIL: ",MSG,!
 QUIT
