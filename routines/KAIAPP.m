KAIAPP ; Private KaiOS file transfer application, MIOWS SSR
 QUIT
serve
 IF $ZCHSET'="M" WRITE "Use ydb_chset=M for binary HTTP.",! QUIT
 IF '$$READY^KAIACCT() WRITE "Password self-test failed. Check MIOWS routine path and database.",! QUIT
 IF $$RANDOM^KAIAUTH()="" WRITE "Secure randomness unavailable.",! QUIT
 DO serve^MIO(9080,"REG^KAIAPP")
 QUIT
REG(CONF)
 SET CONF("templates","root")="templates/",CONF("templates","ext")=".html"
 SET CONF("server","templateDir")="templates"
 SET CONF("server","static","enabled")=1,CONF("server","static","mount")="/public"
 SET CONF("server","static","root")="public",CONF("server","static","dirListing","enabled")=0
 SET CONF("server","timeouts","readBodyMs")=60
 SET CONF("server","limits","maxBodyBytes")=100000000
 SET CONF("server","http","readBodyChunkBytes")=32768
 SET CONF("server","limits","maxBodyScalarBytes")=32768
 SET CONF("server","log","access","enabled")=0
 SET CONF("server","http","defaultResponseHeaders","Cache-Control")="no-store"
 SET CONF("server","http","defaultResponseHeaders","Referrer-Policy")="no-referrer"
 SET CONF("server","http","defaultResponseHeaders","Content-Security-Policy")="default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'"
 DO REG^MIOSTATIC(.CONF)
 DO GET^MIO("/","HOME^KAIAPP")
 DO GET^MIO("/phone","PHONE^KAIAPP")
 DO GET^MIO("/desktop","DESKTOP^KAIAPP")
 DO GET^MIO("/pair-state","STATE^KAIAUTH")
 DO POST^MIO("/login","LOGIN^KAIAUTH")
 DO GET^MIO("/signup","SIGNUP^KAIACCT")
 DO POST^MIO("/signup","REGISTER^KAIACCT")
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
 NEW SID,DATA,ERR,V,A
 SET V=$$VIEW(.REQ,FORCE)
 IF V="phone" DO SIGNIN(.DEV,.CONF,.CTX,V,"",200) QUIT
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO SIGNIN(.DEV,.CONF,.CTX,"desktop","",200) QUIT
 SET A=$$ACCOUNT^KAIAUTH(SID)
 IF A="" DO SIGNIN(.DEV,.CONF,.CTX,"desktop","Sign in again.",401) QUIT
 SET DATA("csrf")=$GET(^KAI2("session",SID,"csrf")),DATA("owner")=1,DATA("account")=A
 DO PAIRINFO^KAIAUTH(.DATA,1,A)
 DO STATS^KAIFILE(A,.DATA)
 DO LIST^KAIFILE(.REQ,.DATA,A)
 DO RENDER^MIO(.DEV,.CONF,.CTX,"desktop-home",.DATA,.ERR)
 QUIT
SIGNIN(DEV,CONF,CTX,V,MSG,STATUS)
 NEW DATA,ERR
 IF V'="phone" SET V="desktop"
 IF MSG'="" SET DATA("error")=MSG
 ; Phone authentication always uses cookie-free forms.
 DO RENDER^MIO(.DEV,.CONF,.CTX,V_"-login",.DATA,.ERR,STATUS)
 QUIT
REPLY(DEV,CONF,CTX,STATUS,MSG)
 NEW DATA,ERR
 SET DATA("message")=MSG
 DO RENDER^MIO(.DEV,.CONF,.CTX,"message",.DATA,.ERR,STATUS)
 QUIT
