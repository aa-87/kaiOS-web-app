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
 IF $GET(^KAI("session",SID,"mode"))="form" QUIT ""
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
 NEW FORM,KEY,ROLE,SECRET,NOW,SID,V,MODE
 SET V=$$VIEW^KAIAPP(.REQ,"")
 IF '$$FORM(.REQ,.FORM) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Invalid form.",400) QUIT
 IF ($GET(FORM("view"))="phone")!($GET(FORM("view"))="desktop") SET V=FORM("view")
 SET KEY=$GET(FORM("key")),ROLE="",SID="",NOW=$$NOW()
 IF $DATA(FORM("key",0)) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Invalid form.",400) QUIT
 ; Accept only eight digits for phone; legacy forms still work without view.
 IF '$DATA(FORM("view")),KEY?8N SET V="phone"
 IF V="phone",KEY'?8N DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Enter all 8 digits.",400) QUIT
 IF V="desktop",'$$HEX(KEY,64) DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Enter your 64-character owner key.",400) QUIT
 SET MODE=""
 IF V="phone",$GET(FORM("compat"))="1",'$DATA(FORM("compat",0)) SET MODE="form"
 LOCK +^KAI("login"):2
 IF '$TEST DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Try again.",503) QUIT
 IF +$GET(^KAI("login","until"))'>NOW KILL ^KAI("login") SET ^KAI("login","until")=NOW+60
 IF +$GET(^KAI("login","tries"))'<10 DO  QUIT
 . LOCK -^KAI("login")
 . DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Too many attempts. Try again in a minute.",429)
 SET ^KAI("login","tries")=$INCREMENT(^KAI("login","tries"))
 SET SECRET=$ZTRNLNM("KAI_OWNER_KEY")
 IF V="desktop",$$HEX(SECRET,64),$$EQUAL(KEY,SECRET) SET ROLE="owner",SID=$$ISSUE(ROLE)
 IF V="phone" DO
 . LOCK +^KAI("pair"):2
 . IF '$TEST QUIT
 . IF $$ACTIVE(NOW) DO
 . . SET ^KAI("pair","tries")=$INCREMENT(^KAI("pair","tries"))
 . . IF $$EQUAL(KEY,$GET(^KAI("pair","code"))) DO
 . . . SET ROLE="phone",SID=$$ISSUE(ROLE,MODE)
 . . . IF SID'="" KILL ^KAI("pair")
 . LOCK -^KAI("pair")
 IF SID'="" KILL ^KAI("login")
 LOCK -^KAI("login")
 IF SID="" DO  QUIT
 . IF ROLE'="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Unable to start session. Try again.",503) QUIT
 . IF V="phone" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Code incorrect or expired. Check the computer for a new code.",401) QUIT
 . DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,V,"Owner key incorrect. Try again.",401)
 IF MODE="form" DO LIBRARY^KAICOMP(.DEV,.CONF,.CTX,SID,"",1) QUIT
 DO COOKIE(.DEV,.CONF,.CTX,SID,604800,$SELECT(ROLE="phone":"/phone?paired=1",1:"/desktop"))
 QUIT
ISSUE(ROLE,MODE)
 NEW SID,C,NOW,I,NEXT
 SET SID=$$RANDOM(),C=$$RANDOM(),NOW=$$NOW()
 IF SID=""!(C="") QUIT ""
 LOCK +^KAI("session"):2
 IF '$TEST QUIT ""
 SET I=""
 FOR  SET I=$ORDER(^KAI("session",I)) QUIT:I=""  IF +$GET(^KAI("session",I,"until"))'>NOW DO REVOKE^KAICOMP(I)
 SET ^KAI("session",SID,"role")=ROLE,^KAI("session",SID,"csrf")=C
 SET ^KAI("session",SID,"until")=NOW+604800
 IF ROLE="phone",$GET(MODE)="form" SET ^KAI("session",SID,"mode")="form",^KAI("session",SID,"until")=NOW+1800
 LOCK -^KAI("session")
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
ACTIVE(NOW)
 QUIT ($GET(^KAI("pair","code"))?8N)&(+$GET(^KAI("pair","until"))>NOW)&(+$GET(^KAI("pair","tries"))<5)
CONFIRM(SID)
 ; Mark a session only after a separate authenticated library request.
 LOCK +^KAI("session"):2
 IF '$TEST QUIT
 IF $GET(^KAI("session",SID,"role"))="phone",+$GET(^KAI("session",SID,"until"))>$$NOW() SET ^KAI("session",SID,"confirmed")=1
 LOCK -^KAI("session")
 QUIT
COUNT(NOW)
 NEW I,N
 SET I="",N=0
 FOR  SET I=$ORDER(^KAI("session",I)) QUIT:I=""  DO
 . IF $GET(^KAI("session",I,"role"))="phone",+$GET(^KAI("session",I,"until"))>NOW,+$GET(^KAI("session",I,"confirmed")) SET N=N+1
 QUIT N
NEWCODE(NOW)
 ; Caller holds the pair lock. Preserve old state if randomness fails.
 NEW C
 SET C=$$CODE()
 IF C="" QUIT 0
 KILL ^KAI("pair")
 SET ^KAI("pair","code")=C,^KAI("pair","until")=NOW+300,^KAI("pair","tries")=0
 QUIT 1
PAIRINFO(DATA,AUTO)
 NEW NOW,N,OK
 SET DATA("phonecount")=0,DATA("seconds")=0,DATA("pairstate")="idle"
 LOCK +^KAI("pair"):2
 IF '$TEST SET DATA("pairstate")="busy" QUIT
 SET NOW=$$NOW(),N=$$COUNT(NOW),DATA("phonecount")=N
 IF N>0 SET DATA("connected")=1,DATA("pairstate")="connected"
 ; First visit: make a code automatically only if no paired phone.
 IF $GET(AUTO),'N,'$$ACTIVE(NOW) SET OK=$$NEWCODE(NOW)
 IF $$ACTIVE(NOW) DO
 . SET DATA("code")=$GET(^KAI("pair","code")),DATA("seconds")=+$GET(^KAI("pair","until"))-NOW
 . SET DATA("pairstate")="waiting"
 LOCK -^KAI("pair")
 QUIT
STATE(DEV,CONF,REQ,CTX)
 NEW SID,DATA
 SET SID=$$SESSION(.REQ)
 IF SID="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Sign in first.",401) QUIT
 IF $GET(^KAI("session",SID,"role"))'="owner" DO TEXT^MIO(.DEV,.CONF,.CTX,"Owner access required.",401) QUIT
 DO PAIRINFO(.DATA,0)
 ; Poll never creates or returns a pairing code or session token.
 DO TEXT^MIO(.DEV,.CONF,.CTX,DATA("pairstate")_"|"_DATA("seconds")_"|"_DATA("phonecount"))
 QUIT
PAIR(DEV,CONF,REQ,CTX)
 NEW SID,FORM,OK
 SET SID=$$SESSION(.REQ)
 IF SID="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in first.") QUIT
 IF $GET(^KAI("session",SID,"role"))'="owner" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Owner access required.") QUIT
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 LOCK +^KAI("pair"):2
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Try again.") QUIT
 SET OK=$$NEWCODE($$NOW())
 LOCK -^KAI("pair")
 IF 'OK DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Unable to create code.") QUIT
 DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/desktop")
 QUIT
LOGOUT(DEV,CONF,REQ,CTX)
 NEW SID,FORM,ROLE
 SET SID=$$SESSION(.REQ)
 IF '$$FORM(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 SET ROLE=$GET(^KAI("session",SID,"role"))
 KILL ^KAI("session",SID)
 DO COOKIE(.DEV,.CONF,.CTX,"",0,$SELECT(ROLE="phone":"/phone",1:"/desktop"))
 QUIT
