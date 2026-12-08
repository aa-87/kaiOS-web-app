KAIAUTH ; Single-owner workspace with short-lived one-use pairing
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
 IF +$GET(^KAI("session",SID,"until"))'>$$NOW() QUIT ""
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
 QUIT $$EQUAL(TOKEN,$GET(^KAI("session",SID,"csrf")))
LOGIN(DEV,CONF,REQ,CTX)
 NEW FORM,KEY,ROLE,SECRET,NOW,SID
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 SET KEY=$GET(FORM("key")),ROLE="",NOW=$$NOW()
 IF $DATA(FORM("key",0)) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 LOCK +^KAI("login"):2
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Try again.") QUIT
 IF +$GET(^KAI("login","until"))'>NOW KILL ^KAI("login") SET ^KAI("login","until")=NOW+60
 IF +$GET(^KAI("login","tries"))'<10 DO  QUIT
 . LOCK -^KAI("login")
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,429,"Too many attempts. Try again in a minute.")
 SET ^KAI("login","tries")=$INCREMENT(^KAI("login","tries"))
 SET SECRET=$ZTRNLNM("KAI_OWNER_KEY")
 IF $$HEX(SECRET,64),$$EQUAL(KEY,SECRET) SET ROLE="owner"
 IF ROLE="",KEY?8N DO
 . LOCK +^KAI("pair"):2
 . IF '$TEST QUIT
 . IF +$GET(^KAI("pair","until"))>NOW,+$GET(^KAI("pair","tries"))<5 DO
 . . SET ^KAI("pair","tries")=$INCREMENT(^KAI("pair","tries"))
 . . IF $$EQUAL(KEY,$GET(^KAI("pair","code"))) SET ROLE="phone" KILL ^KAI("pair")
 . LOCK -^KAI("pair")
 IF ROLE'="" KILL ^KAI("login")
 LOCK -^KAI("login")
 IF ROLE="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Invalid or expired code or key.") QUIT
 SET SID=$$ISSUE(ROLE)
 IF SID="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Unable to start session.") QUIT
 DO COOKIE(.DEV,.CONF,.CTX,SID,604800)
 QUIT
ISSUE(ROLE)
 NEW SID,C,NOW,I,NEXT
 SET SID=$$RANDOM(),C=$$RANDOM(),NOW=$$NOW()
 IF SID=""!(C="") QUIT ""
 LOCK +^KAI("session"):2
 IF '$TEST QUIT ""
 SET I=""
 FOR  SET I=$ORDER(^KAI("session",I)) QUIT:I=""  IF +$GET(^KAI("session",I,"until"))'>NOW KILL ^KAI("session",I)
 SET ^KAI("session",SID,"role")=ROLE,^KAI("session",SID,"csrf")=C
 SET ^KAI("session",SID,"until")=NOW+604800
 LOCK -^KAI("session")
 QUIT SID
COOKIE(DEV,CONF,CTX,SID,AGE)
 NEW H
 SET H("Location")="/",H("Cache-Control")="no-store"
 SET H("Set-Cookie")="kai_session="_SID_"; Path=/; Max-Age="_AGE_"; HttpOnly; SameSite=Lax"
 IF $ZTRNLNM("KAI_INSECURE_LOCAL")'="1" SET H("Set-Cookie")=H("Set-Cookie")_"; Secure"
 DO RESPX^MIOHTTP(.DEV,.CONF,303,.H,"",$GET(CTX("request_id")),.CTX)
 QUIT
PAIR(DEV,CONF,REQ,CTX)
 NEW SID,FORM,C
 SET SID=$$SESSION(.REQ)
 IF SID="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in first.") QUIT
 IF $GET(^KAI("session",SID,"role"))'="owner" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Owner access required.") QUIT
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 SET C=$$CODE()
 IF C="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Unable to create code.") QUIT
 LOCK +^KAI("pair"):2
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Try again.") QUIT
 KILL ^KAI("pair")
 SET ^KAI("pair","code")=C,^KAI("pair","until")=$$NOW()+300,^KAI("pair","tries")=0
 LOCK -^KAI("pair")
 DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/")
 QUIT
LOGOUT(DEV,CONF,REQ,CTX)
 NEW SID,FORM
 SET SID=$$SESSION(.REQ)
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 KILL ^KAI("session",SID)
 DO COOKIE(.DEV,.CONF,.CTX,"",0)
 QUIT
