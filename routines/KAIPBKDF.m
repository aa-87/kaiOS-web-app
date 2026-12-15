KAIPBKDF ; Pure M PBKDF2-HMAC-SHA256, 32-byte derived key
 QUIT
DERIVE(P,S,N)
 ; Reuse MIOSHA256 contexts so HMAC pads are compressed only once.
 NEW K,Z,IP,OP,U,T,I,IC,OC
 IF $ZCHSET'="M" QUIT ""
 IF (N<1)!(N>600000)!((N\1)'=N) QUIT ""
 IF ($ZLENGTH(P)>128)!($ZLENGTH(S)>128) QUIT ""
 SET K=P
 IF $ZLENGTH(K)>64 SET K=$$SHA256RAW^MIOSHA256(K)
 SET K=K_$$REPEAT^MIOSHA256($CHAR(0),64-$ZLENGTH(K)),Z=$CHAR(0)
 ; The leading zero is the YottaDB unused-bit count, not part of the key.
 SET IP=$ZEXTRACT($ZBITXOR(Z_K,Z_$$REPEAT^MIOSHA256($CHAR(54),64)),2,65)
 SET OP=$ZEXTRACT($ZBITXOR(Z_K,Z_$$REPEAT^MIOSHA256($CHAR(92),64)),2,65)
 DO CTXINIT^MIOSHA256(.IC),UPDATE^MIOSHA256(IP,.IC)
 DO CTXINIT^MIOSHA256(.OC),UPDATE^MIOSHA256(OP,.OC)
 ; RFC 8018: U1=PRF(P,S||INT(1)), Ui=PRF(P,U(i-1)), T=XOR(U1..Uc).
 SET U=$$PRF(S_$CHAR(0,0,0,1),.IC,.OC),T=Z_U
 FOR I=2:1:N SET U=$$PRF(U,.IC,.OC),T=$ZBITXOR(T,Z_U)
 QUIT $$RAW2HEX^MIOSHA256($ZEXTRACT(T,2,33))
PRF(D,IC,OC)
 NEW C,R
 MERGE C=IC
 DO UPDATE^MIOSHA256(D,.C)
 SET R=$$FINAL^MIOSHA256(.C)
 KILL C
 MERGE C=OC
 DO UPDATE^MIOSHA256(R,.C)
 QUIT $$FINAL^MIOSHA256(.C)
READY()
 NEW OK
 IF $ZCHSET'="M" QUIT 0
 ; Initialize shared MIOSHA256 tables before serving HTTP.
 LOCK +^KAI2("sha-init"):10
 IF '$TEST QUIT 0
 SET OK=($$SHA256^MIOSHA256("abc")="ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
 IF OK SET OK=($$DERIVE("password","salt",2)="ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43")
 LOCK -^KAI2("sha-init")
 QUIT OK
BENCH
 ; Disposable database only. Warm-up excluded.
 NEW S,T,H,ELAPSED
 IF '$$READY() WRITE "Crypto self-test failed",! ZHALT 1
 SET S="0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
 SET T=$$NOW^KAIAUTH(),H=$$DERIVE("test-password",S,1000),ELAPSED=$$NOW^KAIAUTH()-T
 IF H'="ee0800878a2a13e63f7a9d41fe610953399928efba43d4db37db95c475fb2ba7" WRITE "KDF benchmark vector failed",! ZHALT 1
 WRITE "1000 iterations: ",ELAPSED," seconds (whole-second clock).",!
 WRITE "600000-iteration linear estimate: ",ELAPSED*600," seconds; measure actual login before deployment.",!
 QUIT
