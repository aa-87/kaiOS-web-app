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
 DO POST^MIO("/login","LOGIN^KAIAUTH")
 DO POST^MIO("/pair","PAIR^KAIAUTH")
 DO POST^MIO("/logout","LOGOUT^KAIAUTH")
 DO POST^MIO("/upload","UPLOAD^KAIFILE")
 DO GET^MIO("/file/:id","DOWNLOAD^KAIFILE")
 DO POST^MIO("/remove/:id","REMOVE^KAIFILE")
 QUIT
HOME(DEV,CONF,REQ,CTX)
 NEW SID,DATA,ERR,ROLE
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO RENDER^MIO(.DEV,.CONF,.CTX,"login",.DATA,.ERR) QUIT
 SET ROLE=$GET(^KAI("session",SID,"role"))
 SET DATA("csrf")=$GET(^KAI("session",SID,"csrf"))
 IF ROLE="owner" DO
 . SET DATA("owner")=1
 . LOCK +^KAI("pair"):2
 . IF '$TEST QUIT
 . IF +$GET(^KAI("pair","until"))>$$NOW^KAIAUTH(),+$GET(^KAI("pair","tries"))<5 SET DATA("code")=$GET(^KAI("pair","code"))
 . LOCK -^KAI("pair")
 DO LIST^KAIFILE(.REQ,.DATA)
 DO RENDER^MIO(.DEV,.CONF,.CTX,"home",.DATA,.ERR)
 QUIT
REPLY(DEV,CONF,CTX,STATUS,MSG)
 NEW DATA,ERR
 SET DATA("message")=MSG
 DO RENDER^MIO(.DEV,.CONF,.CTX,"message",.DATA,.ERR,STATUS)
 QUIT
