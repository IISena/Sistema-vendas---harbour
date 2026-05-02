PROCEDURE MODULOVENDAS()

    LOCAL NOPCAO := 0

    CRIARVENDAS()

    DO WHILE .T.

    CLS

    @2,10 SAY "          ========== AREA DE VENDAS =========="
    @4,10 SAY "1 - Registrar nova venda"
    @5,10 SAY "2 - Lisa de vendas realizadas"
    @6,10 SAY "0 - Voltar"
    
    @10,10 SAY "Digite a opcao desejada: "
    INPUT TO NOPCAO

    DO CASE
        CASE NOPCAO == 1
            REGISTRARVENDA()
        CASE NOPCAO == 2
            LISTARVENDAS()
        CASE NOPCAO == 0
            EXIT
        END CASE
    END DO
RETURN

PROCEDURE CRIARVENDAS()

    IF ! FILE("VENDAS.DBF")
        DBCREATE("VENDAS.DBF", { ;
            {"ID_VENDA",    "N",6,0},;
            {"DATA",        "D",8,0},;
            {"ID_CLIENTE",  "N",6,0},;
            {"VALOR",       "N",12,2};  // Mudado de VALOR_TOTAL para VALOR
        })

        USE VENDAS EXCLUSIVE NEW
        INDEX ON ID_VENDA TO VENDAS
        USE
    END IF

    IF ! FILE("RECEBER.DBF")
        DBCREATE("RECEBER.DBF", { ;
            {"ID_VENDA",   "N",6,0},;
            {"CLIENTE",    "N",5,0},;
            {"VENCIMENTO", "D",8,0},;
            {"VALOR",      "N",12,2},;  // Mudado de VALOR_TOTAL para VALOR
            {"STATUS",     "C",1,0};
        })

        USE RECEBER EXCLUSIVE NEW
        INDEX ON ID_VENDA TO RECEBER
        USE
    END IF

RETURN

PROCEDURE REGISTRARVENDA()
    
    LOCAL NCLIENTE := 0
    LOCAL NPROD := 0
    LOCAL NQUANT := 0
    LOCAL NTOTAL := 0
    LOCAL NVENDAID := 0 
    LOCAL DVENC := DATE() + 30
    LOCAL CCONFIRMA := ""
   
    CLS
    @2,10 SAY "          ========== REGISTRO DE VENDA =========="

    // Garantir que as tabelas estão abertas
    IF SELECT("VENDAS") == 0
        USE VENDAS SHARED NEW ALIAS VENDAS
        SET INDEX TO VENDAS
    END IF

    IF SELECT("PRODUTOS") == 0
        USE PRODUTOS SHARED NEW ALIAS PRODUTOS 
        SET INDEX TO PRODUTOS
    END IF

    IF SELECT("RECEBER") == 0
        USE RECEBER SHARED NEW ALIAS RECEBER
        SET INDEX TO RECEBER
    END IF

    @4,10 SAY "ID do cliente: " GET NCLIENTE PICTURE "99999"
    READ
    IF LASTKEY() == 27
        RETURN
    END IF

    @5,10 SAY "ID do produto: " GET NPROD PICTURE "99999"
    READ

    SELECT PRODUTOS
    SEEK NPROD

    IF ! FOUND()
        @8,10 SAY "ATENCAO! Produto nao encontrado!"
        INKEY(2)
        RETURN
    END IF

    @7,10 SAY "Produto: " + PADR(PRODUTOS->DESCRICAO, 30)
    @8,10 SAY "Preco: " + TRANSFORM(PRODUTOS->PRECO, "@E 999,999.99")

    @10,10 SAY "Quantidade: " GET NQUANT PICTURE "9999.99"
    READ

    IF NQUANT <= 0
        RETURN
    END IF

    NTOTAL := NQUANT * PRODUTOS->PRECO
    @12,10 SAY "Valor total da venda: " + TRANSFORM(NTOTAL, "@E 999,999.99")
    
    @13,10 SAY "Deseja confirmar a venda? (SIM/NAO): "
    ACCEPT TO CCONFIRMA
    
    IF UPPER(ALLTRIM(CCONFIRMA)) != "SIM"
        RETURN
    END IF

    SELECT VENDAS
    GO BOTTOM
    NVENDAID := VENDAS->ID_VENDA + 1
    IF NVENDAID <= 0
        NVENDAID := 1
    END IF

    APPEND BLANK
    IF RLOCK()
        REPLACE ID_VENDA WITH NVENDAID
        REPLACE DATA WITH DATE()
        REPLACE ID_CLIENTE WITH NCLIENTE
        REPLACE VALOR_TOTAL WITH NTOTAL
        UNLOCK
    END IF

    SELECT RECEBER
    APPEND BLANK
    IF RLOCK()
        REPLACE ID_VENDA WITH NVENDAID
        REPLACE CLIENTE WITH NCLIENTE
        REPLACE VENCIMENTO WITH DVENC
        REPLACE VALOR_TOTAL WITH NTOTAL  
        REPLACE STATUS WITH "A"
        UNLOCK
    END IF

    @15,10 SAY "Venda " + ALLTRIM(STR(NVENDAID)) + " registrada com sucesso!"
    DBCOMMITALL()
    INKEY(2)
    
RETURN

PROCEDURE LISTARVENDAS()

    LOCAL NLIN := 5
    LOCAL NVALOR_TOTAL := 0
    
    CLS
    @2,10 SAY "          ========== VENDAS REALIZADAS =========="
    @4,10 SAY "VENDA ==== DATA ===== CLIENTE ===== VALOR TOTAL"
    @5,10 SAY REPLICATE("-", 50)

    IF SELECT("VENDAS") == 0 
        USE VENDAS SHARED NEW ALIAS VENDAS
        SET INDEX TO VENDAS
    END IF

    SELECT VENDAS
    GO TOP

    DO WHILE ! EOF()
        @ NLIN, 2 SAY STR(FIELD->ID_VENDA, 6)
        @ NLIN, 10 SAY DTOC(FIELD->DATA)
        @ NLIN, 22 SAY STR(FIELD->ID_CLIENTE, 6)
        
        // Usar FIELD-> garante que é campo da tabela
        @ NLIN, 32 SAY TRANSFORM(FIELD->VALOR_TOTAL, "@E 999,999.99")
        
        NLIN++
        
        IF NLIN > 20
            @ 22,10 SAY "Pressione qualquer tecla para continuar"
            INKEY(0)
            CLS
            @2,10 SAY "          ========== VENDAS REALIZADAS =========="
            @4,10 SAY "VENDA ==== DATA ===== CLIENTE ===== VALOR TOTAL"
            @5,10 SAY REPLICATE("-", 50)
            NLIN := 7
        END IF
        SKIP
    END DO 

    @23,10 SAY "Fim da lista de vendas, pressione qualquer tecla para voltar"
    INKEY(0)
RETURN