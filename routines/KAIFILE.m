KAIFILE ; Bounded private binary storage; no client supplied filesystem paths
 QUIT
VALID(X,MAX)
 NEW I,B,N,J,C,OK
 IF $ZLENGTH(X)>MAX QUIT 0
 SET I=1,OK=1
 FOR  QUIT:I>$ZLENGTH(X)  QUIT:'OK  DO
 . SET B=$ZASCII(X,I),N=0
 . IF B<128 DO  QUIT
 . . IF (B<32)!(B=127)!(B=36)!(B=47)!(B=92) SET OK=0
 . . SET I=I+1
 . IF B>193,B<224 SET N=1
 . IF B>223,B<240 SET N=2
 . IF B>239,B<245 SET N=3
 . IF 'N!(I+N>$ZLENGTH(X)) SET OK=0 QUIT
 . SET C=$ZASCII(X,I+1)
 . IF (B=224)&(C<160) SET OK=0
 . IF (B=237)&(C>159) SET OK=0
 . IF (B=240)&(C<144) SET OK=0
 . IF (B=244)&(C>143) SET OK=0
 . IF (B=194)&(C<160) SET OK=0
 . FOR J=1:1:N SET C=$ZASCII(X,I+J) IF (C<128)!(C>191) SET OK=0
 . SET I=I+N+1
 QUIT OK
NAME(X)
 IF X=""!($EXTRACT(X)=".")!($EXTRACT(X)=" ")!($EXTRACT(X,$LENGTH(X))=" ") QUIT 0
 QUIT $$VALID(X,255)
OWNS(A,I)
 IF '$$EXISTS^KAIACCT(A)!'$$ID(I) QUIT 0
 QUIT $$NAME($GET(^KAI2("lib",A,"meta",I,"name")))

ID(X)
 IF X'?1.12N QUIT 0
 QUIT (X=+X)&(X>0)
TYPE(X)
 NEW E SET E=$$LOW^MIOHTTP($PIECE(X,".",$LENGTH(X,".")))
 QUIT $SELECT(E="mp3":"audio/mpeg",E="ogg":"audio/ogg",E="wav":"audio/wav",E="m4a":"audio/mp4",E="aac":"audio/aac",1:"application/octet-stream")
LIST(REQ,DATA,A)
 NEW Q,P,I,N,C,START,NAME
 IF '$$EXISTS^KAIACCT(A) QUIT
 SET Q=$$QUERY^MIO(.REQ,"q",""),P=$$QUERY^MIO(.REQ,"page","1")
 IF '$$VALID(Q,255) SET Q="",DATA("notice")="Use valid text without path separators or dollar signs."
 IF '$$ID(P)!(+P>100) SET P=1
 SET DATA("q")=Q,DATA("queryurl")=$$URL(Q),DATA("page")=P
 SET START=(P-1)*8,I="",N=0,C=0
 FOR  SET I=$ORDER(^KAI2("lib",A,"meta",I),-1) QUIT:I=""  DO  QUIT:C>8
 . SET NAME=$GET(^KAI2("lib",A,"meta",I,"name"))
 . QUIT:'$$NAME(NAME)
 . IF Q'="",$$LOW^MIOHTTP(NAME)'[$$LOW^MIOHTTP(Q) QUIT
 . SET N=N+1
 . QUIT:N'>START
 . SET C=C+1
 . QUIT:C>8
 . SET DATA("items",C,"id")=I,DATA("items",C,"name")=NAME
 . SET DATA("items",C,"size")=$$SIZE(+$GET(^KAI2("lib",A,"meta",I,"size")))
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
 NEW I,R,B,H,C
 SET R="",H="0123456789ABCDEF"
 FOR I=1:1:$ZLENGTH(Q) DO
 . SET C=$ZEXTRACT(Q,I),B=$ZASCII(Q,I)
 . IF $FIND("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~",C) SET R=R_C QUIT
 . SET R=R_"%"_$EXTRACT(H,(B\16)+1)_$EXTRACT(H,(B#16)+1)
 QUIT R
DISP(NAME)
 NEW I,C,F
 SET F=""
 FOR I=1:1:$ZLENGTH(NAME) SET C=$ZEXTRACT(NAME,I),F=F_$SELECT($FIND("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 ._()-",C):C,1:"_")
 QUIT "attachment; filename="""_F_"""; filename*=UTF-8''"_$$URL(NAME)
STATS(A,DATA)
 NEW I,N,S
 SET I="",N=0,S=0
 IF '$$EXISTS^KAIACCT(A) QUIT
 FOR  SET I=$ORDER(^KAI2("lib",A,"meta",I)) QUIT:I=""  SET N=N+1,S=S+$GET(^KAI2("lib",A,"meta",I,"size"))
 SET DATA("filecount")=N,DATA("used")=$$SIZE(S),DATA("quota")=$$SIZE(+$GET(^KAI2("account",A,"quota")))
 QUIT

UPLOAD(DEV,CONF,REQ,CTX)
 NEW SID,NAME,SIZE,I,CUR,CH,N,J,TOTAL,COUNT,K,ERR,A
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Sign in first.",401) QUIT
 IF $GET(^KAI2("session",SID,"role"))'="owner" DO TEXT^MIO(.DEV,.CONF,.CTX,"Owner access required.",401) QUIT
 SET A=$$ACCOUNT^KAIAUTH(SID)
 IF A="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Sign in again.",401) QUIT
 IF '$$CSRF^KAIAUTH(SID,$$HEADER^MIO(.REQ,"X-Kai-Csrf")) DO TEXT^MIO(.DEV,.CONF,.CTX,"Invalid request.",400) QUIT
 IF $$MEDIATYPE^MIOHTTP($$HEADER^MIO(.REQ,"Content-Type"))'="application/octet-stream" DO TEXT^MIO(.DEV,.CONF,.CTX,"Invalid upload type.",400) QUIT
 SET NAME=$$QUERY^MIO(.REQ,"name",""),SIZE=$$BODYLEN^MIOHTTP(.REQ)
 IF '$$NAME(NAME) DO TEXT^MIO(.DEV,.CONF,.CTX,"Filename must be valid UTF-8, at most 255 bytes, without path separators or dollar signs.",400) QUIT
 IF (SIZE<1)!(SIZE>100000000) DO TEXT^MIO(.DEV,.CONF,.CTX,"File must be 1 byte to 100 MB.",413) QUIT
 LOCK +^KAI2("lib",A,"lock"):5
 IF '$TEST DO TEXT^MIO(.DEV,.CONF,.CTX,"Library busy. Try again.",503) QUIT
 SET K=$GET(^KAI2("lib",A,"pending"))
 IF K'="" DO
 . IF '$DATA(^KAI2("lib",A,"meta",K)) KILL ^KAI2("lib",A,"data",K)
 . KILL ^KAI2("lib",A,"pending")
 SET K="",TOTAL=0,COUNT=0
 FOR  SET K=$ORDER(^KAI2("lib",A,"meta",K)) QUIT:K=""  SET COUNT=COUNT+1,TOTAL=TOTAL+$GET(^KAI2("lib",A,"meta",K,"size"))
 IF (COUNT'<100)!((TOTAL+SIZE)>+$GET(^KAI2("account",A,"quota"))) DO  QUIT
 . LOCK -^KAI2("lib",A,"lock")
 . DO TEXT^MIO(.DEV,.CONF,.CTX,"Library storage or 100-file limit reached.",413)
 SET I=$INCREMENT(^KAI2("lib",A,"seq")),^KAI2("lib",A,"pending")=I,N=0,TOTAL=0
 DO BODYOPEN^MIOHTTP(.REQ,.CUR)
 FOR  QUIT:'$$BODYNEXT^MIOHTTP(.REQ,.CUR,.CH)  DO
 . SET TOTAL=TOTAL+$ZLENGTH(CH)
 . FOR J=1:2048:$ZLENGTH(CH) SET N=N+1,^KAI2("lib",A,"data",I,N)=$ZEXTRACT(CH,J,J+2047)
 IF TOTAL'=SIZE DO  QUIT
 . KILL ^KAI2("lib",A,"data",I),^KAI2("lib",A,"pending")
 . LOCK -^KAI2("lib",A,"lock")
 . DO TEXT^MIO(.DEV,.CONF,.CTX,"Incomplete upload.",400)
 TSTART ():SERIAL
 SET ^KAI2("lib",A,"meta",I,"name")=NAME,^KAI2("lib",A,"meta",I,"size")=SIZE,^KAI2("lib",A,"meta",I,"chunks")=N
 KILL ^KAI2("lib",A,"pending")
 TCOMMIT
 LOCK -^KAI2("lib",A,"lock")
 DO TEXT^MIO(.DEV,.CONF,.CTX,"Uploaded.",201)
 QUIT
DOWNLOAD(DEV,CONF,REQ,CTX)
 NEW SID,I,H,NAME,N,J,CH,A
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/") QUIT
 SET A=$$ACCOUNT^KAIAUTH(SID)
 IF A="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in again.") QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 LOCK +^KAI2("lib",A,"file",I):3
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"File busy.") QUIT
 SET NAME=$GET(^KAI2("lib",A,"meta",I,"name")),N=+$GET(^KAI2("lib",A,"meta",I,"chunks"))
 IF '$$NAME(NAME)!(N<1) DO  QUIT
 . LOCK -^KAI2("lib",A,"file",I)
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.")
 SET H("Content-Type")=$$TYPE(NAME),H("Content-Disposition")=$$DISP(NAME)
 SET H("Cache-Control")="private, no-store",H("X-Content-Type-Options")="nosniff"
 DO STREAMBEGIN^MIOHTTP(.DEV,.CONF,200,.H,$GET(CTX("request_id")),.CTX,"GET")
 FOR J=1:1:N DO STREAMWRITE^MIOHTTP(.DEV,$GET(^KAI2("lib",A,"data",I,J)))
 DO STREAMEND^MIOHTTP(.DEV)
 LOCK -^KAI2("lib",A,"file",I)
 QUIT
DETAIL(DEV,CONF,REQ,CTX)
 NEW SID,I,NAME,DATA,ERR,A
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,"phone","Session missing. Enter a new phone code.",401) QUIT
 SET A=$$ACCOUNT^KAIAUTH(SID)
 IF A="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in again.") QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 SET NAME=$GET(^KAI2("lib",A,"meta",I,"name"))
 IF '$$NAME(NAME) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 SET DATA("name")=NAME,DATA("id")=I,DATA("encoded")=$$URL(NAME)
 SET DATA("size")=$$SIZE(+$GET(^KAI2("lib",A,"meta",I,"size")))
 DO RENDER^MIO(.DEV,.CONF,.CTX,"phone-file",.DATA,.ERR)
 QUIT
SAVE(DEV,CONF,REQ,CTX)
 ; Native browser download with an explicit filename and fixed byte length.
 ; Keep the desktop /file route unchanged. Never put session credentials in URLs.
 NEW SID,I
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO SIGNIN^KAIAPP(.DEV,.CONF,.CTX,"phone","Download session missing. Enter a new phone code.",401) QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 DO SEND(.DEV,.CONF,.REQ,.CTX,I,$$ACCOUNT^KAIAUTH(SID))
 QUIT
SEND(DEV,CONF,REQ,CTX,I,A)
 NEW H,NAME,N,J,CH,SIZE,LEN
 IF '$$EXISTS^KAIACCT(A) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 LOCK +^KAI2("lib",A,"file",I):3
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"File busy.") QUIT
 SET NAME=$GET(^KAI2("lib",A,"meta",I,"name")),N=+$GET(^KAI2("lib",A,"meta",I,"chunks")),SIZE=+$GET(^KAI2("lib",A,"meta",I,"size"))
 IF '$$NAME(NAME)!(N<1)!(SIZE<1) DO  QUIT
 . LOCK -^KAI2("lib",A,"file",I)
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.")
 ; Check stored chunks before advertising Content-Length.
 SET LEN=0
 FOR J=1:1:N SET LEN=LEN+$ZLENGTH($GET(^KAI2("lib",A,"data",I,J)))
 IF LEN'=SIZE DO  QUIT
 . LOCK -^KAI2("lib",A,"file",I)
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,500,"File is incomplete.")
 SET H("Content-Type")="application/octet-stream",H("Content-Disposition")=$$DISP(NAME)
 SET H("Content-Length")=SIZE,H("Cache-Control")="private, no-store",H("X-Content-Type-Options")="nosniff"
 ; Pinned MIOWS RESP merges caller headers after computing default Content-Length.
 ; Send headers first and then bounded raw chunks; HEAD sends only headers.
 DO RESPX^MIOHTTP(.DEV,.CONF,200,.H,"",$GET(CTX("request_id")),.CTX)
 IF $$LOW^MIOHTTP($GET(REQ("method")))'="head" DO
 . FOR J=1:1:N DO WRITE^MIOSOCK(DEV,$GET(^KAI2("lib",A,"data",I,J)))
 . SET ^TMP($J,"MIOHTTP","RESP","bytes")=+$GET(^TMP($J,"MIOHTTP","RESP","bytes"))+SIZE
 LOCK -^KAI2("lib",A,"file",I)
 QUIT
REMOVE(DEV,CONF,REQ,CTX)
 NEW SID,FORM,I,A
 SET SID=$$SESSION^KAIAUTH(.REQ)
 IF SID="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in first.") QUIT
 IF $GET(^KAI2("session",SID,"role"))'="owner" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Owner access required.") QUIT
 SET A=$$ACCOUNT^KAIAUTH(SID)
 IF A="" DO REPLY^KAIAPP(.DEV,.CONF,.CTX,401,"Sign in again.") QUIT
 IF '$$FORM^KAIAUTH(.REQ,.FORM) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid form.") QUIT
 IF '$$CSRF^KAIAUTH(SID,$GET(FORM("csrf"))) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,400,"Invalid request.") QUIT
 SET I=$$PARAM^MIO(.REQ,"id")
 IF '$$ID(I) DO REPLY^KAIAPP(.DEV,.CONF,.CTX,404,"File not found.") QUIT
 LOCK +^KAI2("lib",A,"lock"):5
 IF '$TEST DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"Library busy.") QUIT
 LOCK +^KAI2("lib",A,"file",I):3
 IF '$TEST DO  QUIT
 . LOCK -^KAI2("lib",A,"lock")
 . DO REPLY^KAIAPP(.DEV,.CONF,.CTX,503,"File busy.")
 KILL ^KAI2("lib",A,"meta",I),^KAI2("lib",A,"data",I)
 LOCK -^KAI2("lib",A,"file",I),-^KAI2("lib",A,"lock")
 DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/desktop")
 QUIT
