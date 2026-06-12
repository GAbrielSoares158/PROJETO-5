//PROJ5JCL JOB (PROJ5),'GABRIEL FERREIRA',CLASS=A,
//          MSGCLASS=A,MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*
//*=============================================================*
//* PROJETO 5 - PROCESSAMENTO DE TRANSACOES BANCARIAS          *
//* SEMANA 7 - ACELERAMAKER MONTREAL                           *
//*=============================================================*
//*
//********************************************
//* STEP 1 - COMPILAR O PROGRAMA COBOL
//********************************************
//COB      EXEC IKFCBL00,
//         PARM='NOTRUNC,NODYNAM'
//SYSIN    DD DSN=HERC01.PROJ5.COBOL(PROCTAN),DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSLIN   DD DSN=&&OBJSET,DISP=(NEW,PASS),
//            UNIT=SYSDA,SPACE=(TRK,(3,3))
//*
//********************************************
//* STEP 2 - LINK-EDICAO
//********************************************
//LKED     EXEC PGM=IEWL,
//         PARM='LIST,MAP',
//         COND=(8,LT,COB)
//SYSLIN   DD DSN=&&OBJSET,DISP=(OLD,DELETE)
//SYSLMOD  DD DSN=HERC01.PROJ5.LOADLIB(PROCTAN),DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSUT1   DD UNIT=SYSDA,SPACE=(TRK,(10,10))
//*
//********************************************
//* STEP 3 - ORDENAR CLIENTES
//********************************************
//SORTCLI  EXEC PGM=SORT,COND=(8,LT,LKED)
//SYSOUT   DD SYSOUT=*
//SORTIN   DD DSN=HERC01.PROJ5.CLIENTE,DISP=SHR
//SORTOUT  DD DSN=HERC01.PROJ5.CLIENTE.ORD,
//            DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,
//            SPACE=(TRK,(1,1)),
//            DCB=(RECFM=FB,LRECL=44,BLKSIZE=440)
//SYSIN    DD *
  SORT FIELDS=(1,5,CH,A)
/*
//*
//********************************************
//* STEP 4 - ORDENAR TRANSACOES
//********************************************
//SORTTRX  EXEC PGM=SORT,COND=(8,LT,LKED)
//SYSOUT   DD SYSOUT=*
//SORTIN   DD DSN=HERC01.PROJ5.TRNSCOES,DISP=SHR
//SORTOUT  DD DSN=HERC01.PROJ5.TRNSCOES.ORD,
//            DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,
//            SPACE=(TRK,(1,1)),
//            DCB=(RECFM=FB,LRECL=20,BLKSIZE=200)
//SYSIN    DD *
  SORT FIELDS=(1,5,CH,A)
/*
//*
//********************************************
//* STEP 5 - EXECUTAR PROGRAMA
//********************************************
//EXECPGM  EXEC PGM=PROCTAN,COND=(8,LT,LKED)
//STEPLIB  DD DSN=HERC01.PROJ5.LOADLIB,DISP=SHR
//SYSOUT   DD SYSOUT=*
//CLIENTES DD DSN=HERC01.PROJ5.CLIENTE.ORD,DISP=SHR
//TRNSCOES DD DSN=HERC01.PROJ5.TRNSCOES.ORD,DISP=SHR
//SAIDA    DD DSN=HERC01.PROJ5.SAIDA,
//            DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,
//            SPACE=(TRK,(1,1)),
//            DCB=(RECFM=FB,LRECL=44,BLKSIZE=440)
//RELATORIO DD DSN=HERC01.PROJ5.RELATORIO,
//            DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,
//            SPACE=(TRK,(1,1)),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=800)
//ERROS    DD DSN=HERC01.PROJ5.ERROS,
//            DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,
//            SPACE=(TRK,(1,1)),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=800)
