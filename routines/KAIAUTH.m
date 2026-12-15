KAIAUTH ; Account-scoped workspace with short-lived one-use pairing
 QUIT
NOW() QUIT ($PIECE($HOROLOG,",",1)*86400)+$PIECE($HOROLOG,",",2)
HEX(X,N)
 NEW I,OK
 IF $LENGTH(X)'=N QUIT 0
 SET OK=1
 FOR I=1:1:N IF '$FIND("0123456789abcdef",$EXTRACT(X,I)) SET OK=0
 QUIT OK
EQUAL(A,B)
 NEW I,D
 IF $LENGTH(A)'=$LENGTH(B) QUIT 0
 SET D=0
 FOR I=1:1:$LENGTH(A) SET D=D+($ASCII(A,I)'=$ASCII(B,I))
 QUIT D=0
RANDOM()
 NEW F,O,X,I,B,H,Y,OK,$ETRAP
 SET F="/dev/urandom",O=$IO,Y="",H="0123456789abcdef"
 SET $ETRAP="SET $ECODE="""" CLOSE F USE O QUIT """""
 OPEN F:(readonly:fixed:recordsize=32:chset="M"):2
 IF '$TEST QUIT ""
 USE F READ X#32:2 SET OK=$TEST
 CLOSE F USE O
 IF 'OK!($ZLENGTH(X)'=32) QUIT ""
 FOR I=1:1:32 SET B=$ZASCII(X,I),Y=Y_$EXTRACT(H,(B\16)+1)_$EXTRACT(H,(B#16)+1)
 QUIT Y
CODE()
 NEW R,I,N
 SET R=$$RANDOM()
 IF R="" QUIT ""
 SET N=0
 FOR I=1:1:8 SET N=N*16+$FIND("0123456789abcdef",$EXTRACT(R,I))-2
 QUIT $EXTRACT("00000000"_(N#100000000),$LENGTH("00000000"_(N#100000000))-7,$LENGTH("00000000"_(N#100000000)))
SESSION(REQ)
 NEW SID
 SET SID=$$COOKIE^MIOAUTHCTX(.REQ,"kai_session")
 IF '$$HEX(SID,64) QUIT ""
 IF +$GET(^KAI2("session",SID,"until"))'>$$NOW() QUIT ""
 IF $GET(^KAI2("session",SID,"mode"))="form" QUIT ""
 IF $$ACCOUNT(SID)="" QUIT ""
 IF $GET(^KAI2("session",SID,"role"))'="owner" QUIT ""
 QUIT SID
FORM(REQ,FORM)
 NEW RAW,ERR
 KILL FORM
 IF $$MEDIATYPE^MIOHTTP($$HEADER^MIO(.REQ,"Content-Type"))'="application/x-www-form-urlencoded" QUIT 0
 IF '$$BODY^MIO(.REQ,.RAW,.ERR,2048) QUIT 0
 DO DECODEFORM^MIOFNC(RAW,.FORM)
 QUIT 1
CSRF(SID,TOKEN)
 IF SID="" QUIT 0
 IF '$$HEX(TOKEN,64) QUIT 0
 QUIT $$EQUAL(TOKEN,$GET(^KAI2("session",SID,"csrf")))
ACCOUNT(SID)
 NEW A
 IF '$$HEX(SID,64) QUIT ""
 SET A=$GET(^KAI2("session",SID,"account"))
 IF '$$EXISTS^KAIACCT(A) QUIT ""
 QUIT A
LOGIN(DEV,CONF,REQ,CTX)
 NEW F,V,A,SID,KEY,OK
 SET V=$$VIEW^KAIAPP(.REQ,"")
 IF '$$FORM(.REQ,.F) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Invalid form.",400) QUIT
 IF $GET(F("view"))="phone" SET V="phone"
 IF $GET(F("view"))="desktop" SET V="desktop"
 IF '$$SAME^KAIACCT(.REQ) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Request origin not accepted. Open the site directly and try again.",400) QUIT
 IF V="phone" DO  QUIT
 . SET KEY=$GET(F("key"))
 . IF (KEY'?8N)!$DATA(F("key",0)) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Enter all 8 digits.",400) QUIT
 . IF '$$RATE^KAIACCT("pair","global",20,60) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Too many attempts. Try again shortly.",429) QUIT
 . SET SID=$$REDEEM(KEY)
 . IF SID="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Code incorrect or expired. Get a new code.",401) QUIT
 . DO LIBRARY^KAICOMP(.DEV,.CONF,.CTX,SID,"",1)
 SET A=$$LOW^MIOHTTP($GET(F("username")))
 IF $DATA(F("username",0))!$DATA(F("password",0)) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Invalid form.",400) QUIT
 IF '$$USER^KAIACCT(A) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Invalid username or password.",401) QUIT
 IF '$$RATE^KAIACCT("login","global",120,60) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Try again shortly.",429) QUIT
 IF '$$RATE^KAIACCT("login-user",A,5,60) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Try again shortly.",429) QUIT
 LOCK +^KAI2("kdf"):0
 IF '$TEST DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Account service busy. Try again shortly.",503) QUIT
 SET OK=$$VERIFY^KAIACCT(A,$GET(F("password")))
 LOCK -^KAI2("kdf")
 IF 'OK DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Invalid username or password.",401) QUIT
 SET SID=$$ISSUE("owner","",A)
 IF SID="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Unable to start session.",503) QUIT
 DO COOKIE(.DEV,.CONF,.CTX,SID,604800,"/desktop")
 QUIT
ISSUE(ROLE,MODE,A)
 NEW SID,C,NOW,I
 IF '$$EXISTS^KAIACCT($GET(A)) QUIT ""
 IF (ROLE'="owner")&(ROLE'="phone") QUIT ""
 SET SID=$$RANDOM(),C=$$RANDOM(),NOW=$$NOW()
 IF SID=""!(C="") QUIT ""
 LOCK +^KAI2("session"):2
 IF '$TEST QUIT ""
 SET I=""
 FOR  SET I=$ORDER(^KAI2("session",I)) QUIT:I=""  IF +$GET(^KAI2("session",I,"until"))'>NOW DO REVOKE^KAICOMP(I)
 SET ^KAI2("session",SID,"role")=ROLE,^KAI2("session",SID,"csrf")=C,^KAI2("session",SID,"account")=A
 SET ^KAI2("session",SID,"until")=NOW+604800
 IF ROLE="phone" SET ^KAI2("session",SID,"mode")="form",^KAI2("session",SID,"until")=NOW+1800
 LOCK -^KAI2("session")
 QUIT SID
COOKIE(DEV,CONF,CTX,SID,AGE,PATH)
 NEW H,BODY
 SET BODY=""
 SET H("Location")=$SELECT($GET(PATH)="/phone?paired=1":"/phone?paired=1",$GET(PATH)="/phone":"/phone",$GET(PATH)="/desktop":"/desktop",1:"/"),H("Cache-Control")="no-store"
 SET H("Set-Cookie")="kai_session="_SID_"; Path=/; Max-Age="_AGE_"; HttpOnly; SameSite=Lax"
 IF $ZTRNLNM("KAI_INSECURE_LOCAL")'="1" SET H("Set-Cookie")=H("Set-Cookie")_"; Secure"
 IF $GET(PATH)="/phone?paired=1" DO
 . SET H("Content-Type")="text/html; charset=utf-8"
 . SET BODY="<!doctype html><html><head><meta name=""viewport"" content=""width=device-width, initial-scale=1""></head><body><p>Code accepted.</p><p><a href=""/phone?paired=1"">Open my files</a></p></body></html>"
 DO RESPX^MIOHTTP(.DEV,.CONF,303,.H,BODY,$GET(CTX("request_id")),.CTX)
 QUIT
ACTIVE(A,NOW)
 NEW C
 SET C=$GET(^KAI2("pair",A,"code"))
 IF C'?8N QUIT 0
 QUIT ($GET(^KAI2("code",C))=A)&(+$GET(^KAI2("pair",A,"until"))>NOW)

CONFIRM(SID)
 ; Mark a session only after a separate authenticated library request.
 LOCK +^KAI2("session"):2
 IF '$TEST QUIT
 IF $GET(^KAI2("session",SID,"role"))="phone",+$GET(^KAI2("session",SID,"until"))>$$NOW() SET ^KAI2("session",SID,"confirmed")=1
 LOCK -^KAI2("session")
 QUIT
COUNT(A,NOW)
 NEW I,N
 SET I="",N=0
 FOR  SET I=$ORDER(^KAI2("session",I)) QUIT:I=""  DO
 . IF $GET(^KAI2("session",I,"account"))=A,$GET(^KAI2("session",I,"role"))="phone",+$GET(^KAI2("session",I,"until"))>NOW,+$GET(^KAI2("session",I,"confirmed")) SET N=N+1
 QUIT N
NEWCODE(A,NOW)
 ; Caller holds global pair lock; codes are globally unique.
 NEW C,OLD,I,B,X
 IF '$$EXISTS^KAIACCT(A) QUIT 0
 SET X=""
 FOR  SET X=$ORDER(^KAI2("code",X)) QUIT:X=""  DO
 . SET B=$GET(^KAI2("code",X))
 . IF '$$ACTIVE(B,NOW) KILL ^KAI2("code",X)
 SET C=""
 FOR I=1:1:20 DO  QUIT:C'=""
 . SET B=$$CODE()
 . IF B="" QUIT
 . IF $DATA(^KAI2("code",B)) QUIT
 . SET C=B
 IF C="" QUIT 0
 SET OLD=$GET(^KAI2("pair",A,"code"))
 IF OLD'="",$GET(^KAI2("code",OLD))=A KILL ^KAI2("code",OLD)
 KILL ^KAI2("pair",A)
 SET ^KAI2("pair",A,"code")=C,^KAI2("pair",A,"until")=NOW+300,^KAI2("code",C)=A
 QUIT 1
REDEEM(C)
 NEW A,SID,NOW
 IF C'?8N QUIT ""
 LOCK +^KAI2("pair"):2
 IF '$TEST QUIT ""
 SET NOW=$$NOW(),A=$GET(^KAI2("code",C)),SID=""
 IF A'="",$$ACTIVE(A,NOW),$GET(^KAI2("pair",A,"code"))=C DO
 . SET SID=$$ISSUE("phone","form",A)
 . IF SID'="" KILL ^KAI2("pair",A),^KAI2("code",C)
 LOCK -^KAI2("pair")
 QUIT SID
PAIRINFO(DATA,AUTO,A)
 NEW NOW,N,OK
 SET DATA("phonecount")=0,DATA("seconds")=0,DATA("pairstate")="idle"
 IF '$$EXISTS^KAIACCT(A) QUIT
 LOCK +^KAI2("pair"):2
 IF '$TEST SET DATA("pairstate")="busy" QUIT
 SET NOW=$$NOW(),N=$$COUNT(A,NOW),DATA("phonecount")=N
 IF N>0 SET DATA("connected")=1,DATA("pairstate")="connected"
 IF $GET(AUTO),'N,'$$ACTIVE(A,NOW) SET OK=$$NEWCODE(A,NOW)
 IF $$ACTIVE(A,NOW) DO
 . SET DATA("code")=$GET(^KAI2("pair",A,"code")),DATA("seconds")=+$GET(^KAI2("pair",A,"until"))-NOW
 . SET DATA("pairstate")="waiting"
 LOCK -^KAI2("pair")
 QUIT
STATE(DEV,CONF,REQ,CTX)
 NEW SID,DATA
 SET SID=$$SESSION(.REQ)
 IF SID="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Sign in first.",401) QUIT
 IF $GET(^KAI2("session",SID,"role"))'="owner" DO TEXT^MIO(.DEV,.CONF,.CTX,"Owner access required.",401) QUIT
 DO PAIRINFO(.DATA,0,$$ACCOUNT(SID))
 ; Poll never creates or returns a pairing code or session token.
 DO TEXT^MIO(.DEV,.CONF,.CTX,DATA("pairstate")_"|"_DATA("seconds")_"|"_DATA("phonecount"))
 QUIT
PAIR(DEV,CONF,REQ,CTX)
 NEW SID,FORM,OK
 SET SID=$$SESSION(.REQ)
 IF SID="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in first.") QUIT
 IF $GET(^KAI2("session",SID,"role"))'="owner" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Owner access required.") QUIT
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 LOCK +^KAI2("pair"):2
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Try again.") QUIT
 SET OK=$$NEWCODE($$ACCOUNT(SID),$$NOW())
 LOCK -^KAI2("pair")
 IF 'OK DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Unable to create code.") QUIT
 DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/desktop")
 QUIT
LOGOUT(DEV,CONF,REQ,CTX)
 NEW SID,FORM,ROLE
 SET SID=$$SESSION(.REQ)
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 SET ROLE=$GET(^KAI2("session",SID,"role"))
 KILL ^KAI2("session",SID)
 DO COOKIE(.DEV,.CONF,.CTX,"",0,$SELECT(ROLE="phone":"/phone",1:"/desktop"))
 QUIT
