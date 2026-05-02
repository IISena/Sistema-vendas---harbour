PROCEDURE MENUESTOQUE()

    LOCAL NOPCAO := 0

    DO WHILE .T.

    CLS

    @1,2 SAY "USUARIO: " + CUSUARIOLOGADO + " (" + CNIVELACESSO +")"
    @2,10 SAY "          ========== CONTROLE DE ESTOQUE =========="
    @4,10 SAY "1 - Entrada de mercadoria"
    @5,10 SAY "2 - Saida de mercadoria"
    @6,10 SAY "3 - Listar estoque atual de produtos"
    @7,10 SAY "0 - Voltar"

    @9,10 SAY "Digite a opcao desejada: "
    INPUT TO NOPCAO

   DO CASE
        CASE NOPCAO == 1; MOVIMENTARESTOQUE("E")
        CASE NOPCAO == 2; MOVIMENTARESTOQUE("S")
        CASE NOPCAO == 3; LISTARSALDO()
        CASE NOPCAO == 0; EXIT
        END CASE
    END DO
RETURN

PROCEDURE CRIARMOVIMENTO()

    IF ! FILE("MOVIMENTO.DBF")
        DBCREATE("MOVIMENTO.DBF",{;
        {"DATA", "D",8,0},;
        {"PROD_ID", "N",5,0},;
        {"TIPO", "C",1,0},;
        {"QUANTIDADE", "N",10,2},;
        {"USER", "C",15,0};
        })
    END IF
RETURN

PROCEDURE MOVIMENTARESTOQUE(CTIPO)

    LOCAL NID := 0
    LOCAL NQTD := 0
    LOCAL CCONFIRMA := SPACE(1)
    LOCAL LPRODUTOSABERTO := .F.

    CRIARMOVIMENTO()

    CLS

    @2,10 SAY IF(CTIPO == "E", "========== ENTRADA DE ESTOQUE ==========", "========== SAIDA DE ESTOQUE ==========")
    
    @4,10 SAY "Digite o ID do produto: "
    ACCEPT TO NID
    NID := VAL(NID)

    // Verificar se produtos já está aberto
    IF SELECT("PRODUTOS") != 0
        LPRODUTOSABERTO := .T.
        SELECT PRODUTOS
    ELSE
        LPRODUTOSABERTO := .F.  // Marca que foi esta função que abriu
        USE PRODUTOS SHARED
        SET INDEX TO PRODUTOS
        SET ORDER TO 1
    END IF

    SEEK NID

    IF ! FOUND()
        @6,10 SAY "ERRO: Produto ID " + ALLTRIM(STR(NID)) + " nao encontrado!"
        INKEY(0)
        IF !LPRODUTOSABERTO
            USE
        END IF
        RETURN
    END IF

    @6,10 SAY "Produto: " + DESCRICAO
    @7,10 SAY "Estoque atual: " + TRANSFORM(ESTOQUE, "@E 999,999.99")

    @9,10 SAY "Quantidade a " + IF(CTIPO == "E", "acrescentar", "diminuir") + ": "
    ACCEPT TO NQTD
    NQTD := VAL(NQTD)

    IF NQTD <= 0
        @12,10 SAY "Quantidade invalida!"
        INKEY(0)
        IF !LPRODUTOSABERTO
            USE
        END IF
        RETURN
    END IF

    IF CTIPO == "S" .AND. (ESTOQUE - NQTD) < 0
        @12,10 SAY "ATENCAO: Estoque ficara negativo!"
        @13,10 SAY "Confirma movimentacao? (S/N): "
        ACCEPT TO CCONFIRMA
        CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))
        IF CCONFIRMA != "S"
            IF !LPRODUTOSABERTO
                USE
            END IF
            RETURN
        END IF
    END IF

    // Atualizar estoque
    IF RLOCK()
        IF CTIPO == "E"
            REPLACE ESTOQUE WITH ESTOQUE + NQTD
        ELSE
            REPLACE ESTOQUE WITH ESTOQUE - NQTD
        END IF
        UNLOCK

        // Registrar movimentação
        USE MOVIMENTO SHARED NEW
        
        APPEND BLANK
        REPLACE DATA WITH DATE()
        REPLACE PROD_ID WITH NID
        REPLACE TIPO WITH CTIPO
        REPLACE QUANTIDADE WITH NQTD
        REPLACE USER WITH CUSUARIOLOGADO
        
        USE  // Fecha MOVIMENTO

        @15,10 SAY "Movimentacao realizada com sucesso!"
    ELSE
        @15,10 SAY "Nao foi possivel movimentar o estoque!"
    END IF

    // FECHA A TABELA SOMENTE SE FOI ESTA FUNÇÃO QUE ABRIU
    IF !LPRODUTOSABERTO
        USE
    END IF
    
    INKEY(0)

RETURN

PROCEDURE LISTARSALDO()

    LOCAL NLIN := 5
    LOCAL LPRODUTOSABERTO := .F.

    CLS
    
    @1,2 SAY "========== LISTA DE ESTOQUE ATUAL =========="
    @2,0 SAY REPLICATE("-",80)
    @3,2 SAY "ID   DESCRICAO                       ESTOQUE ATUAL"
    @4,0 SAY REPLICATE("-",80)

    // Verificar se produtos já está aberto
    IF SELECT("PRODUTOS") != 0
        LPRODUTOSABERTO := .T.
        SELECT PRODUTOS
    ELSE
        LPRODUTOSABERTO := .F.
        USE PRODUTOS SHARED
        SET INDEX TO PRODUTOS
        SET ORDER TO 1
    END IF

    GO TOP

    DO WHILE ! EOF()
        @ NLIN, 2 SAY STR(ID, 4)
        @ NLIN, 7 SAY PADR(DESCRICAO, 35)
        @ NLIN, 45 SAY TRANSFORM(ESTOQUE, "@E 999,999.99")

        NLIN++

        IF NLIN > 20
            @22,2 SAY "Pressione qualquer tecla para continuar..."
            INKEY(0)
            CLS
            @1,2 SAY "========== LISTA DE ESTOQUE ATUAL =========="
            @2,0 SAY REPLICATE("-",80)
            @3,2 SAY "ID   DESCRICAO                       ESTOQUE ATUAL"
            @4,0 SAY REPLICATE("-",80)
            NLIN := 5
        END IF
        SKIP
    END DO
    
    @ NLIN+1,2 SAY "Fim da lista, pressione ENTER para voltar!"
    
    // FECHA A TABELA SOMENTE SE FOI ESTA FUNÇÃO QUE ABRIU
    IF !LPRODUTOSABERTO
        USE
    END IF
    
    INKEY(0)

RETURN



    
    
