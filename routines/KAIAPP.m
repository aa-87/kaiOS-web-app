KAIAPP ; Private KaiOS file transfer application, MIOWS SSR
 QUIT
serve
 NEW SECRET
 SET SECRET=$ZTRNLNM("KAI_OWNER_KEY")
 IF $ZCHSET'="M" WRITE "Use ydb_chset=M for binary HTTP.",! QUIT
 IF '$$HEX^KAIAUTH(SECRET,64) WRITE "Set KAI_OWNER_KEY to 64 lowercase hex characters.",! QUIT
 IF $$RANDOM^KAIAUTH()="" WRITE "Secure randomness unavailable.",! QUIT
 DO serve^MIO(9080,"REG^KAIAPP")
 QUIT
REG(CONF)
 SET CONF("templates","root")="templates/",CONF("templates","ext")=".html"
 SET CONF("server","templateDir")="templates"
 SET CONF("server","static","enabled")=1,CONF("server","static","mount")="/public"
 SET CONF("server","static","root")="public",CONF("server","static","dirListing","enabled")=0
 SET CONF("server","timeouts","readBodyMs")=60
 SET CONF("server","limits","maxBodyBytes")=10485760
 SET CONF("server","log","access","enabled")=0
 SET CONF("server","http","defaultResponseHeaders","Cache-Control")="no-store"
 SET CONF("server","http","defaultResponseHeaders","Referrer-Policy")="no-referrer"
 DO REG^MIOSTATIC(.CONF)
 DO GET^MIO("/","HOME^KAIAPP")
 DO GET^MIO("/phone","PHONE^KAIAPP")
 DO GET^MIO("/desktop","DESKTOP^KAIAPP")
 DO GET^MIO("/pair-state","STATE^KAIAUTH")
 DO POST^MIO("/login","LOGIN^KAIAUTH")
 DO POST^MIO("/phone/compat","PAGE^KAICOMP")
 DO GET^MIO("/phone-ticket/:id/:name","SAVE^KAICOMP")
 DO HEAD^MIO("/phone-ticket/:id/:name","SAVE^KAICOMP")
 DO POST^MIO("/pair","PAIR^KAIAUTH")
 DO POST^MIO("/logout","LOGOUT^KAIAUTH")
 DO POST^MIO("/upload","UPLOAD^KAIFILE")
 DO GET^MIO("/file/:id","DOWNLOAD^KAIFILE")
 DO GET^MIO("/phone/file/:id","DETAIL^KAIFILE")
 DO GET^MIO("/save/:id/:name","SAVE^KAIFILE")
 DO HEAD^MIO("/save/:id/:name","SAVE^KAIFILE")
 DO POST^MIO("/remove/:id","REMOVE^KAIFILE")
 QUIT
HOME(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.REQ,.CTX,"")
 QUIT
PHONE(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.REQ,.CTX,"phone")
 QUIT
DESKTOP(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.REQ,.CTX,"desktop")
 QUIT
VIEW(REQ,FORCE)
 IF (FORCE="phone")!(FORCE="desktop") QUIT FORCE
 IF $$LOW^MIOHTTP($$HEADER^MIO(.REQ,"User-Agent"))["kaios" QUIT "phone"
 QUIT "desktop"
PAGE(DEV,CONF,REQ,CTX,FORCE)
 NEW SID,DATA,ERR,ROLE,V
 SET V=$$VIEW(.REQ,FORCE),SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO  QUIT
 . IF V="phone",$$QUERY^MIO(.REQ,"paired","")="1" DO SIGNIN(.DEV,.CONF,.CTX,V,"Phone code accepted, but the session cookie was not returned. Check cookies and the HTTPS address, then get a new code.",200) QUIT
 . DO SIGNIN(.DEV,.CONF,.CTX,V,"",200)
 SET ROLE=$GET(^KAI("session",SID,"role"))
 IF ROLE="phone" SET V="phone" DO CONFIRM^KAIAUTH(SID)
 SET DATA("csrf")=$GET(^KAI("session",SID,"csrf"))
 IF V="desktop",ROLE="owner" DO
 . SET DATA("owner")=1,DATA("base")="/desktop"
 . DO PAIRINFO^KAIAUTH(.DATA,1)
 IF V="phone" SET DATA("base")="/phone"
 DO LIST^KAIFILE(.REQ,.DATA)
 DO RENDER^MIO(.DEV,.CONF,.CTX,V_"-home",.DATA,.ERR)
 QUIT
SIGNIN(DEV,CONF,CTX,V,MSG,STATUS)
 NEW DATA,ERR
 IF V'="phone" SET V="desktop"
 IF MSG'="" SET DATA("error")=MSG
 IF V="phone",MSG["session cookie" SET DATA("compat")=1
 DO RENDER^MIO(.DEV,.CONF,.CTX,V_"-login",.DATA,.ERR,STATUS)
 QUIT
REPLY(DEV,CONF,CTX,STATUS,MSG)
 NEW DATA,ERR
 SET DATA("message")=MSG
 DO RENDER^MIO(.DEV,.CONF,.CTX,"message",.DATA,.ERR,STATUS)
 QUIT
