KAIFILE ; Bounded private binary storage; no client supplied filesystem paths
 QUIT
VALID(X,MAX)
 NEW I,OK
 IF $LENGTH(X)>MAX QUIT 0
 SET OK=1
 FOR I=1:1:$LENGTH(X) IF '$FIND("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 ._()-",$EXTRACT(X,I)) SET OK=0
 QUIT OK
NAME(X)
 IF X=""!($EXTRACT(X)=".")!($EXTRACT(X)=" ")!($EXTRACT(X,$LENGTH(X))=" ") QUIT 0
 QUIT $$VALID(X,100)
ID(X)
 IF X'?1.12N QUIT 0
 QUIT (X=+X)&(X>0)
TYPE(X)
 NEW E SET E=$$LOW^MIOHTTP($PIECE(X,".",$LENGTH(X,".")))
 QUIT $SELECT(E="mp3":"audio/mpeg",E="ogg":"audio/ogg",E="wav":"audio/wav",E="m4a":"audio/mp4",E="aac":"audio/aac",1:"application/octet-stream")
LIST(REQ,DATA)
 NEW Q,P,I,N,C,START,NAME
 SET Q=$$QUERY^MIO(.REQ,"q",""),P=$$QUERY^MIO(.REQ,"page","1")
 IF '$$VALID(Q,60) SET Q="",DATA("notice")="Use letters, numbers, spaces, dots, underscores, dashes or parentheses."
 IF '$$ID(P)!(+P>100) SET P=1
 SET DATA("q")=Q,DATA("queryurl")=$$URL(Q),DATA("page")=P
 SET START=(P-1)*8,I="",N=0,C=0
 FOR  SET I=$ORDER(^KAI("meta",I),-1) QUIT:I=""  DO  QUIT:C>8
 . SET NAME=$GET(^KAI("meta",I,"name"))
 . QUIT:'$$NAME(NAME)
 . IF Q'="",$$LOW^MIOHTTP(NAME)'[$$LOW^MIOHTTP(Q) QUIT
 . SET N=N+1
 . QUIT:N'>START
 . SET C=C+1
 . QUIT:C>8
 . SET DATA("items",C,"id")=I,DATA("items",C,"name")=NAME
 . SET DATA("items",C,"size")=$$SIZE(+$GET(^KAI("meta",I,"size")))
 . SET DATA("items",C,"kind")=$SELECT($$TYPE(NAME)["audio/":"Music",1:"File")
 . IF $GET(DATA("owner")) SET DATA("items",C,"remove")=1
 IF P>1 SET DATA("prev")=P-1
 IF C>8 SET DATA("next")=P+1
 QUIT
SIZE(N)
 IF N<1024 QUIT N_" B"
 IF N<1048576 QUIT $JUSTIFY(N/1024,0,1)_" KB"
 QUIT $JUSTIFY(N/1048576,0,1)_" MB"
URL(Q)
 NEW I,R
 SET R=""
 FOR I=1:1:$LENGTH(Q) SET R=R_$SELECT($EXTRACT(Q,I)=" ":"%20",1:$EXTRACT(Q,I))
 QUIT R
UPLOAD(DEV,CONF,REQ,CTX)
 NEW SID,NAME,SIZE,I,CUR,CH,N,J,TOTAL,COUNT,K,ERR
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Sign in first.",401) QUIT
 IF $GET(^KAI("session",SID,"role"))'="owner" DO TEXT^MIO(.DEV,.CONF,.CTX,"Owner access required.",401) QUIT
 IF '$$CSRF^KAIAUTH(SID,$$HEADER^MIO(.REQ,"X-Kai-Csrf")) DO TEXT^MIO(.DEV,.CONF,.CTX,"Invalid request.",400) QUIT
 IF $$MEDIATYPE^MIOHTTP($$HEADER^MIO(.REQ,"Content-Type"))'="application/octet-stream" DO TEXT^MIO(.DEV,.CONF,.CTX,"Invalid upload type.",400) QUIT
 SET NAME=$$QUERY^MIO(.REQ,"name",""),SIZE=$$BODYLEN^MIOHTTP(.REQ)
 IF '$$NAME(NAME) DO TEXT^MIO(.DEV,.CONF,.CTX,"Use a simple filename (letters, digits, spaces, . _ - parentheses).",400) QUIT
 IF SIZE<1!(SIZE>10485760) DO TEXT^MIO(.DEV,.CONF,.CTX,"File must be 1 byte to 10 MiB.",413) QUIT
 LOCK +^KAI("files"):5
 IF '$TEST DO TEXT^MIO(.DEV,.CONF,.CTX,"Library busy. Try again.",503) QUIT
 SET K=$GET(^KAI("pending"))
 IF K'="" DO
 . IF '$DATA(^KAI("meta",K)) KILL ^KAI("data",K)
 . KILL ^KAI("pending")
 SET K="",TOTAL=0,COUNT=0
 FOR  SET K=$ORDER(^KAI("meta",K)) QUIT:K=""  SET COUNT=COUNT+1,TOTAL=TOTAL+$GET(^KAI("meta",K,"size"))
 IF COUNT'<100!(TOTAL+SIZE>209715200) DO  QUIT
 . LOCK -^KAI("files")
 . DO TEXT^MIO(.DEV,.CONF,.CTX,"Library limit: 100 files or 200 MiB.",413)
 SET I=$INCREMENT(^KAI("seq")),^KAI("pending")=I,N=0,TOTAL=0
 DO BODYOPEN^MIOHTTP(.REQ,.CUR)
 FOR  QUIT:'$$BODYNEXT^MIOHTTP(.REQ,.CUR,.CH)  DO
 . SET TOTAL=TOTAL+$ZLENGTH(CH)
 . FOR J=1:2048:$ZLENGTH(CH) SET N=N+1,^KAI("data",I,N)=$ZEXTRACT(CH,J,J+2047)
 IF TOTAL'=SIZE DO  QUIT
 . KILL ^KAI("data",I),^KAI("pending")
 . LOCK -^KAI("files")
 . DO TEXT^MIO(.DEV,.CONF,.CTX,"Incomplete upload.",400)
 TSTART ():SERIAL
 SET ^KAI("meta",I,"name")=NAME,^KAI("meta",I,"size")=SIZE,^KAI("meta",I,"chunks")=N
 KILL ^KAI("pending")
 TCOMMIT
 LOCK -^KAI("files")
 DO TEXT^MIO(.DEV,.CONF,.CTX,"Uploaded.",201)
 QUIT
DOWNLOAD(DEV,CONF,REQ,CTX)
 NEW SID,I,H,NAME,N,J,CH
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/") QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 LOCK +^KAI("file",I):3
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"File busy.") QUIT
 SET NAME=$GET(^KAI("meta",I,"name")),N=+$GET(^KAI("meta",I,"chunks"))
 IF '$$NAME(NAME)!(N<1) DO  QUIT
 . LOCK -^KAI("file",I)
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.")
 SET H("Content-Type")=$$TYPE(NAME),H("Content-Disposition")="attachment; filename="""_NAME_""""
 SET H("Cache-Control")="private, no-store",H("X-Content-Type-Options")="nosniff"
 DO STREAMBEGIN^MIOHTTP(.DEV,.CONF,200,.H,$GET(CTX("request_id")),.CTX,"GET")
 FOR J=1:1:N DO STREAMWRITE^MIOHTTP(.DEV,$GET(^KAI("data",I,J)))
 DO STREAMEND^MIOHTTP(.DEV)
 LOCK -^KAI("file",I)
 QUIT
DETAIL(DEV,CONF,REQ,CTX)
 NEW SID,I,NAME,DATA,ERR
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,"phone","Session missing. Enter a new phone code.",401) QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 SET NAME=$GET(^KAI("meta",I,"name"))
 IF '$$NAME(NAME) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 SET DATA("name")=NAME,DATA("id")=I,DATA("encoded")=$$URL(NAME)
 SET DATA("size")=$$SIZE(+$GET(^KAI("meta",I,"size")))
 DO RENDER^MIO(.DEV,.CONF,.CTX,"phone-file",.DATA,.ERR)
 QUIT
SAVE(DEV,CONF,REQ,CTX)
 ; Native browser download with an explicit filename and fixed byte length.
 ; Keep the desktop /file route unchanged. Never put session credentials in URLs.
 NEW SID,I
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,"phone","Download session missing. Enter a new phone code.",401) QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 DO SEND(.DEV,.CONF,.REQ,.CTX,I)
 QUIT
SEND(DEV,CONF,REQ,CTX,I)
 NEW H,NAME,N,J,CH,SIZE,LEN
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 LOCK +^KAI("file",I):3
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"File busy.") QUIT
 SET NAME=$GET(^KAI("meta",I,"name")),N=+$GET(^KAI("meta",I,"chunks")),SIZE=+$GET(^KAI("meta",I,"size"))
 IF '$$NAME(NAME)!(N<1)!(SIZE<1) DO  QUIT
 . LOCK -^KAI("file",I)
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.")
 ; Check stored chunks before advertising Content-Length.
 SET LEN=0
 FOR J=1:1:N SET LEN=LEN+$ZLENGTH($GET(^KAI("data",I,J)))
 IF LEN'=SIZE DO  QUIT
 . LOCK -^KAI("file",I)
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,500,"File is incomplete.")
 SET H("Content-Type")="application/octet-stream",H("Content-Disposition")="attachment; filename="""_NAME_""""
 SET H("Content-Length")=SIZE,H("Cache-Control")="private, no-store",H("X-Content-Type-Options")="nosniff"
 ; Pinned MIOWS RESP merges caller headers after computing default Content-Length.
 ; Send headers first and then bounded raw chunks; HEAD sends only headers.
 DO RESPX^MIOHTTP(.DEV,.CONF,200,.H,"",$GET(CTX("request_id")),.CTX)
 IF $$LOW^MIOHTTP($GET(REQ("method")))'="head" DO
 . FOR J=1:1:N DO WRITE^MIOSOCK(DEV,$GET(^KAI("data",I,J)))
 . SET ^TMP($J,"MIOHTTP","RESP","bytes")=+$GET(^TMP($J,"MIOHTTP","RESP","bytes"))+SIZE
 LOCK -^KAI("file",I)
 QUIT
REMOVE(DEV,CONF,REQ,CTX)
 NEW SID,FORM,I
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in first.") QUIT
 IF $GET(^KAI("session",SID,"role"))'="owner" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Owner access required.") QUIT
 IF '$$FORM^KAIAUTH(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF^KAIAUTH(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 LOCK +^KAI("files"):5
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Library busy.") QUIT
 LOCK +^KAI("file",I):3
 IF '$TEST DO  QUIT
 . LOCK -^KAI("files")
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"File busy.")
 KILL ^KAI("meta",I),^KAI("data",I)
 LOCK -^KAI("file",I),-^KAI("files")
 DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/desktop")
 QUIT
