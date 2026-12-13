KAICOMP ; Explicit cookie-free phone sessions; no owner privileges
 QUIT
VALID(SID)
 IF '$$HEX^KAIAUTH(SID,64) QUIT 0
 IF $GET(^KAI("session",SID,"role"))'="phone" QUIT 0
 IF $GET(^KAI("session",SID,"mode"))'="form" QUIT 0
 QUIT +$GET(^KAI("session",SID,"until"))>$$NOW^KAIAUTH()
PAGE(DEV,CONF,REQ,CTX)
 NEW F,SID,OP
 IF '$$FORM^KAIAUTH(.REQ,.F) DO FAIL(.DEV,.CONF,.CTX) QUIT
 SET SID=$GET(F("token")),OP=$GET(F("op"))
 IF $DATA(F("token",0))!$DATA(F("op",0)) DO FAIL(.DEV,.CONF,.CTX) QUIT
 IF '$$VALID(SID) DO FAIL(.DEV,.CONF,.CTX) QUIT
 DO CONFIRM^KAIAUTH(SID)
 IF OP="logout" DO  QUIT
 . LOCK +^KAI("session"):2
 . IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Try again.") QUIT
 . DO REVOKE(SID)
 . LOCK -^KAI("session")
 . DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/phone")
 IF OP="file" DO DETAIL(.DEV,.CONF,.CTX,SID,$GET(F("id"))) QUIT
 IF OP="list" DO LIBRARY(.DEV,.CONF,.CTX,SID,$GET(F("q")),$GET(F("page"),1)) QUIT
 DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid phone action.")
 QUIT
LIBRARY(DEV,CONF,CTX,SID,Q,P)
 NEW DATA,REQ,ERR
 IF '$$VALID(SID) DO FAIL(.DEV,.CONF,.CTX) QUIT
 SET REQ("query","q")=Q,REQ("query","page")=P,DATA("token")=SID
 DO LIST^KAIFILE(.REQ,.DATA)
 DO RENDER^MIO(.DEV,.CONF,.CTX,"compat-home",.DATA,.ERR)
 QUIT
DETAIL(DEV,CONF,CTX,SID,I)
 NEW DATA,NAME,T,ERR
 IF '$$ID^KAIFILE(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 SET NAME=$GET(^KAI("meta",I,"name"))
 IF '$$NAME^KAIFILE(NAME) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 SET T=$$ISSUE(SID,I)
 IF T="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Unable to prepare download. Go back and try again.") QUIT
 SET DATA("token")=SID,DATA("ticket")=T,DATA("id")=I,DATA("name")=NAME,DATA("encoded")=$$URL^KAIFILE(NAME)
 SET DATA("size")=$$SIZE^KAIFILE(+$GET(^KAI("meta",I,"size")))
 DO RENDER^MIO(.DEV,.CONF,.CTX,"compat-file",.DATA,.ERR)
 QUIT
ISSUE(SID,I)
 ; One outstanding ticket per form session, five minutes max.
 NEW T,OLD,NOW
 IF '$$ID^KAIFILE(I) QUIT ""
 SET T=$$RANDOM^KAIAUTH()
 IF T="" QUIT ""
 LOCK +^KAI("session"):2
 IF '$TEST QUIT ""
 IF '$$VALID(SID) LOCK -^KAI("session") QUIT ""
 SET NOW=$$NOW^KAIAUTH(),OLD=$GET(^KAI("session",SID,"ticket"))
 IF OLD'="" KILL ^KAI("ticket",OLD)
 SET ^KAI("session",SID,"ticket")=T
 SET ^KAI("ticket",T,"sid")=SID,^KAI("ticket",T,"id")=I
 SET ^KAI("ticket",T,"until")=NOW+300
 LOCK -^KAI("session")
 QUIT T
CHECK(T,I)
 NEW SID
 IF '$$HEX^KAIAUTH(T,64) QUIT 0
 IF '$$ID^KAIFILE(I) QUIT 0
 SET SID=$GET(^KAI("ticket",T,"sid"))
 IF '$$VALID(SID) QUIT 0
 IF $GET(^KAI("session",SID,"ticket"))'=T QUIT 0
 IF $GET(^KAI("ticket",T,"id"))'=I QUIT 0
 QUIT +$GET(^KAI("ticket",T,"until"))>$$NOW^KAIAUTH()
SAVE(DEV,CONF,REQ,CTX)
 NEW T,I,OK
 SET T=$$QUERY^MIO(.REQ,"ticket",""),I=$$PARAM^MIO(.REQ,"id")
 LOCK +^KAI("session"):2
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Try again.") QUIT
 SET OK=$$CHECK(T,I)
 LOCK -^KAI("session")
 IF 'OK DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Download link expired. Go back and select the file again.") QUIT
 DO SEND^KAIFILE(.DEV,.CONF,.REQ,.CTX,I)
 QUIT
REVOKE(SID)
 ; Caller holds session lock. Remove the associated download capability.
 NEW T
 SET T=$GET(^KAI("session",SID,"ticket"))
 IF T'="" KILL ^KAI("ticket",T)
 KILL ^KAI("session",SID)
 QUIT
FAIL(DEV,CONF,CTX)
 DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,"phone","Compatibility session ended. Create a new code and connect again.",401)
 QUIT
