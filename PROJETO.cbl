      *===============================================================*
      * PROJ5 - PROCESSAMENTO DE TRANSACOES BANCARIAS                 *
      * ACELERAMAKER MONTREAL - SEMANA 7                              *
      *===============================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROCTAN.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CLIENTES   ASSIGN TO CLIENTES
                             FILE STATUS IS ST-CLI.
           SELECT TRNSCOES   ASSIGN TO TRNSCOES
                             FILE STATUS IS ST-TRX.
           SELECT SAIDA      ASSIGN TO SAIDA
                             FILE STATUS IS ST-SAI.
           SELECT RELATORIO  ASSIGN TO RELATORIO
                             FILE STATUS IS ST-REL.
           SELECT ERROS      ASSIGN TO ERROS
                             FILE STATUS IS ST-ERR.

       DATA DIVISION.
       FILE SECTION.

       FD CLIENTES
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 44 CHARACTERS.
       01 REG-CLI.
           05 CLI-ID          PIC 9(05).
           05 CLI-NOME        PIC X(30).
           05 CLI-SALDO       PIC 9(09).

       FD TRNSCOES
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 20 CHARACTERS.
       01 REG-TRX.
           05 TRX-CLI-ID      PIC 9(05).
           05 TRX-ID          PIC 9(05).
           05 TRX-TIPO        PIC X(01).
           05 TRX-VALOR       PIC 9(09).

       FD SAIDA
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 44 CHARACTERS.
       01 REG-SAI.
           05 SAI-ID          PIC 9(05).
           05 SAI-NOME        PIC X(30).
           05 SAI-SALDO       PIC 9(09).

       FD RELATORIO
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 80 CHARACTERS.
       01 REG-REL             PIC X(80).

       FD ERROS
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 80 CHARACTERS.
       01 REG-ERR             PIC X(80).

       WORKING-STORAGE SECTION.

       01 ST-CLI              PIC XX VALUE SPACES.
       01 ST-TRX              PIC XX VALUE SPACES.
       01 ST-SAI              PIC XX VALUE SPACES.
       01 ST-REL              PIC XX VALUE SPACES.
       01 ST-ERR              PIC XX VALUE SPACES.

       01 WS-FIM-CLI          PIC X VALUE 'N'.
       01 WS-FIM-TRX          PIC X VALUE 'N'.

       01 WS-SALDO            PIC 9(09) VALUE ZEROS.
       01 WS-TOT-CRED         PIC 9(09) VALUE ZEROS.
       01 WS-TOT-DEB          PIC 9(09) VALUE ZEROS.

       01 WS-CNT-CLI          PIC 9(06) VALUE ZEROS.
       01 WS-CNT-TRX          PIC 9(06) VALUE ZEROS.
       01 WS-CNT-CRED         PIC 9(06) VALUE ZEROS.
       01 WS-CNT-DEB          PIC 9(06) VALUE ZEROS.
       01 WS-CNT-ERR          PIC 9(06) VALUE ZEROS.

       01 WS-LINHA            PIC X(80) VALUE SPACES.
       01 WS-ID-DISP          PIC 9(05) VALUE ZEROS.
       01 WS-VAL-DISP         PIC 9(09) VALUE ZEROS.

       PROCEDURE DIVISION.

       0000-INICIO.
           OPEN INPUT  CLIENTES
           OPEN INPUT  TRNSCOES
           OPEN OUTPUT SAIDA
           OPEN OUTPUT RELATORIO
           OPEN OUTPUT ERROS

           READ CLIENTES
               AT END MOVE 'S' TO WS-FIM-CLI
           END-READ

           READ TRNSCOES
               AT END MOVE 'S' TO WS-FIM-TRX
           END-READ

           GO TO 1000-PROCESSAR.

       1000-PROCESSAR.
           IF WS-FIM-CLI = 'S' AND WS-FIM-TRX = 'S'
               GO TO 9000-ESTATISTICAS
           END-IF

           IF WS-FIM-TRX = 'S'
               PERFORM 2000-GRAVA-CLI-SEM-TRX
               READ CLIENTES
                   AT END MOVE 'S' TO WS-FIM-CLI
               END-READ
               GO TO 1000-PROCESSAR
           END-IF

           IF WS-FIM-CLI = 'S'
               PERFORM 5000-ERRO-CLI-INEXISTENTE
               READ TRNSCOES
                   AT END MOVE 'S' TO WS-FIM-TRX
               END-READ
               GO TO 1000-PROCESSAR
           END-IF

           IF CLI-ID = TRX-CLI-ID
               PERFORM 3000-PROCESSAR-CLIENTE
               GO TO 1000-PROCESSAR
           END-IF

           IF CLI-ID < TRX-CLI-ID
               PERFORM 2000-GRAVA-CLI-SEM-TRX
               READ CLIENTES
                   AT END MOVE 'S' TO WS-FIM-CLI
               END-READ
               GO TO 1000-PROCESSAR
           END-IF

           IF CLI-ID > TRX-CLI-ID
               PERFORM 5000-ERRO-CLI-INEXISTENTE
               READ TRNSCOES
                   AT END MOVE 'S' TO WS-FIM-TRX
               END-READ
               GO TO 1000-PROCESSAR
           END-IF.

       2000-GRAVA-CLI-SEM-TRX.
           ADD 1 TO WS-CNT-CLI
           MOVE CLI-ID    TO SAI-ID
           MOVE CLI-NOME  TO SAI-NOME
           MOVE CLI-SALDO TO SAI-SALDO
           WRITE REG-SAI.

       3000-PROCESSAR-CLIENTE.
           ADD 1 TO WS-CNT-CLI
           MOVE CLI-SALDO TO WS-SALDO
           MOVE ZEROS     TO WS-TOT-CRED
           MOVE ZEROS     TO WS-TOT-DEB

       3100-LOOP-TRX.
           IF WS-FIM-TRX = 'S' OR TRX-CLI-ID NOT EQUAL CLI-ID
               GO TO 3200-GRAVA-RELATORIO
           END-IF

           ADD 1 TO WS-CNT-TRX
           PERFORM 4000-VALIDA-TRX

           READ TRNSCOES
               AT END MOVE 'S' TO WS-FIM-TRX
           END-READ
           GO TO 3100-LOOP-TRX.

       3200-GRAVA-RELATORIO.
           MOVE CLI-ID    TO WS-ID-DISP
           STRING 'CLIENTE: ' WS-ID-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-REL FROM WS-LINHA
           MOVE SPACES TO WS-LINHA

           MOVE WS-TOT-CRED TO WS-VAL-DISP
           STRING 'TOTAL CREDITOS: ' WS-VAL-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-REL FROM WS-LINHA
           MOVE SPACES TO WS-LINHA

           MOVE WS-TOT-DEB TO WS-VAL-DISP
           STRING 'TOTAL DEBITOS:  ' WS-VAL-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-REL FROM WS-LINHA
           MOVE SPACES TO WS-LINHA

           MOVE CLI-ID    TO SAI-ID
           MOVE CLI-NOME  TO SAI-NOME
           MOVE WS-SALDO  TO SAI-SALDO
           WRITE REG-SAI

           READ CLIENTES
               AT END MOVE 'S' TO WS-FIM-CLI
           END-READ.

       4000-VALIDA-TRX.
           IF TRX-TIPO NOT EQUAL 'C' AND
              TRX-TIPO NOT EQUAL 'D'
               PERFORM 5100-ERRO-TIPO-INVALIDO
               GO TO 4000-FIM
           END-IF

           IF TRX-VALOR = ZEROS
               PERFORM 5200-ERRO-VALOR-ZERO
               GO TO 4000-FIM
           END-IF

           IF TRX-TIPO = 'C'
               ADD TRX-VALOR TO WS-SALDO
               ADD TRX-VALOR TO WS-TOT-CRED
               ADD 1 TO WS-CNT-CRED
               GO TO 4000-FIM
           END-IF

           IF TRX-TIPO = 'D'
               IF TRX-VALOR > WS-SALDO
                   PERFORM 5300-ERRO-SALDO
               ELSE
                   SUBTRACT TRX-VALOR FROM WS-SALDO
                   ADD TRX-VALOR TO WS-TOT-DEB
                   ADD 1 TO WS-CNT-DEB
               END-IF
           END-IF.

       4000-FIM.
           EXIT.

       5000-ERRO-CLI-INEXISTENTE.
           ADD 1 TO WS-CNT-ERR
           MOVE TRX-CLI-ID TO WS-ID-DISP
           STRING 'ERRO: CLIENTE NAO ENCONTRADO - ID '
                  WS-ID-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-ERR FROM WS-LINHA
           MOVE SPACES TO WS-LINHA.

       5100-ERRO-TIPO-INVALIDO.
           ADD 1 TO WS-CNT-ERR
           MOVE TRX-CLI-ID TO WS-ID-DISP
           STRING 'ERRO: TIPO DE TRANSACAO INVALIDO - ID '
                  WS-ID-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-ERR FROM WS-LINHA
           MOVE SPACES TO WS-LINHA.

       5200-ERRO-VALOR-ZERO.
           ADD 1 TO WS-CNT-ERR
           MOVE TRX-CLI-ID TO WS-ID-DISP
           STRING 'ERRO: VALOR DE TRANSACAO INVALIDO - ID '
                  WS-ID-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-ERR FROM WS-LINHA
           MOVE SPACES TO WS-LINHA.

       5300-ERRO-SALDO.
           ADD 1 TO WS-CNT-ERR
           MOVE TRX-CLI-ID TO WS-ID-DISP
           STRING 'ERRO: SALDO INSUFICIENTE - ID '
                  WS-ID-DISP
               DELIMITED SIZE INTO WS-LINHA
           WRITE REG-ERR FROM WS-LINHA
           MOVE SPACES TO WS-LINHA.

       9000-ESTATISTICAS.
           DISPLAY '****************************************'
           DISPLAY 'ESTATISTICAS DE PROCESSAMENTO'
           DISPLAY '****************************************'
           DISPLAY 'CLIENTES PROCESSADOS.....: ' WS-CNT-CLI
           DISPLAY 'TRANSACOES PROCESSADAS...: ' WS-CNT-TRX
           DISPLAY 'CREDITOS PROCESSADOS.....: ' WS-CNT-CRED
           DISPLAY 'DEBITOS PROCESSADOS......: ' WS-CNT-DEB
           DISPLAY 'ERROS ENCONTRADOS........: ' WS-CNT-ERR
           DISPLAY 'FIM DO PROCESSAMENTO'

           CLOSE CLIENTES
           CLOSE TRNSCOES
           CLOSE SAIDA
           CLOSE RELATORIO
           CLOSE ERROS

           STOP RUN.
