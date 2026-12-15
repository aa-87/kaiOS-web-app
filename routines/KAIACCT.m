KAIACCT ; Account creation and password verification
 QUIT
USER(A)
 NEW I,OK
 IF ($LENGTH(A)<3)!($LENGTH(A)>32) QUIT 0
 IF $EXTRACT(A)'?1L QUIT 0
 SET OK=1
 FOR I=1:1:$LENGTH(A) IF '$FIND("abcdefghijklmnopqrstuvwxyz0123456789_-",$EXTRACT(A,I)) SET OK=0
 QUIT OK
EXISTS(A)
 IF '$$USER($GET(A)) QUIT 0
 QUIT $DATA(^KAI2("account",A,"hash"))#2
PASS(P)
 NEW I,OK,B
 IF ($ZLENGTH(P)<12)!($ZLENGTH(P)>128) QUIT 0
 SET OK=1
 FOR I=1:1:$ZLENGTH(P) SET B=$ZASCII(P,I) IF (B<32)!(B=127) SET OK=0
 QUIT OK
HASH(P,S)
 ; Keep ASCII hex salt bytes, iteration count and digest format unchanged.
 IF '$$HEX^KAIAUTH(S,64) QUIT ""
 QUIT $$DERIVE^KAIPBKDF(P,S,600000)
READY()
 QUIT $$READY^KAIPBKDF()

SAME(REQ)
 ; Browser Fetch Metadata reflects the public origin, even behind a proxy.
 ; Reject explicitly cross-origin requests; allow older clients without
 ; Origin/Fetch Metadata, as required by the keypad-only phone path.
 NEW O,H,F
 SET O=$$LOW^MIOHTTP($$HEADER^MIO(.REQ,"Origin")),H=$$LOW^MIOHTTP($$HEADER^MIO(.REQ,"Host"))
 SET F=$$LOW^MIOHTTP($$HEADER^MIO(.REQ,"Sec-Fetch-Site"))
 IF (F="cross-site")!(F="same-site") QUIT 0
 IF F="same-origin" QUIT 1
 IF O="" QUIT 1
 IF O="null" QUIT 0
 IF H="" QUIT 0
 QUIT (O=("https://"_H))!(O=("http://"_H))

RATE(K,A,MAX,WINDOW)
 NEW N,OK
 LOCK +^KAI2("rate",K,A):1
 IF '$TEST QUIT 0
 SET N=$$NOW^KAIAUTH()
 IF +$GET(^KAI2("rate",K,A,"until"))'>N KILL ^KAI2("rate",K,A) SET ^KAI2("rate",K,A,"until")=N+WINDOW
 SET OK=(+$GET(^KAI2("rate",K,A,"count"))<MAX)
 IF OK SET ^KAI2("rate",K,A,"count")=$INCREMENT(^KAI2("rate",K,A,"count"))
 LOCK -^KAI2("rate",K,A)
 QUIT OK
CREATE(A,P)
 NEW S,H
 IF '$$USER(A)!'$$PASS(P) QUIT 0
 IF $$EXISTS(A) QUIT 0
 SET S=$$RANDOM^KAIAUTH()
 IF S="" QUIT 0
 SET H=$$HASH(P,S)
 IF H="" QUIT 0
 LOCK +^KAI2("account",A):2
 IF '$TEST QUIT 0
 IF $$EXISTS(A) LOCK -^KAI2("account",A) QUIT 0
 TSTART ():SERIAL
 SET ^KAI2("account",A,"salt")=S,^KAI2("account",A,"hash")=H
 SET ^KAI2("account",A,"kdf")="pbkdf2-sha256-600000",^KAI2("account",A,"quota")=500000000
 TCOMMIT
 LOCK -^KAI2("account",A)
 QUIT 1
VERIFY(A,P)
 NEW S,H,E
 IF '$$USER(A)!'$$PASS(P) QUIT 0
 SET S=$GET(^KAI2("account",A,"salt"),"0000000000000000000000000000000000000000000000000000000000000000")
 SET E=$GET(^KAI2("account",A,"hash"))
 SET H=$$HASH(P,S)
 IF H="" QUIT 0
 IF '$$EXISTS(A) QUIT 0
 IF $GET(^KAI2("account",A,"kdf"))'="pbkdf2-sha256-600000" QUIT 0
 QUIT $$EQUAL^KAIAUTH(H,E)
SIGNUP(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"",200)
 QUIT
PAGE(DEV,CONF,CTX,MSG,STATUS)
 NEW DATA,ERR
 IF MSG'="" SET DATA("error")=MSG
 DO RENDER^MIO(.DEV,.CONF,.CTX,"signup",.DATA,.ERR,STATUS)
 QUIT
REGISTER(DEV,CONF,REQ,CTX)
 NEW F,A,P,OK
 IF '$$FORM^KAIAUTH(.REQ,.F) DO PAGE(.DEV,.CONF,.CTX,"Invalid form.",400) QUIT
 IF '$$SAME(.REQ) DO PAGE(.DEV,.CONF,.CTX,"Request origin not accepted. Open the site directly and try again.",400) QUIT
 IF $DATA(F("username",0))!$DATA(F("password",0)) DO PAGE(.DEV,.CONF,.CTX,"Invalid form.",400) QUIT
 SET A=$$LOW^MIOHTTP($GET(F("username"))),P=$GET(F("password"))
 IF '$$USER(A)!'$$PASS(P) DO PAGE(.DEV,.CONF,.CTX,"Use 3-32 username characters and a 12-128 byte password.",400) QUIT
 IF '$$RATE("signup","global",20,60) DO PAGE(.DEV,.CONF,.CTX,"Try again shortly.",429) QUIT
 LOCK +^KAI2("kdf"):0
 IF '$TEST DO PAGE(.DEV,.CONF,.CTX,"Account service busy. Try again shortly.",503) QUIT
 SET OK=$$CREATE(A,P)
 LOCK -^KAI2("kdf")
 IF 'OK DO PAGE(.DEV,.CONF,.CTX,"Unable to create account. Choose another username or try again.",400) QUIT
 DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/desktop")
 QUIT
