PROCEDURE MAIN()

    LOCAL LSAIR := .F.

    SET DATE BRITISH
    SET CENTURY ON
    SET DELETED ON
    SET SCOREBOARD OFF

IF ! TELALOGIN()
    CLS
    ?"Tentativas de login excecidas, fechando o sistema!"
    INKEY(2)
RETURN
END IF

DO WHILE ! LSAIR

    CLS

    LSAIR := MENUPRINCIPAL()

END DO
?
?"Encerrando o sistema..."
?"Usuario: " + cUSUARIOLOGADO
INKEY(1)

RETURN

FUNCTION MENUPRINCIPAL()

    LOCAL NOPCAO := 0

    @0,0 SAY REPLICATE("-", 80)
    @1,2 SAY "EMPRESA: GFSENA LTDA"
    @1,50 SAY "DATA: " +DTOC(DATE())
    @2,2 SAY "USUARIO: " + ALLTRIM(CUSUARIOLOGADO)
    @2,50 SAY "NIVEL: " + IF(CNIVELACESSO == "G", "GERENCIAL", "OPERADOR")
    @3,0 SAY REPLICATE("-", 80)



    @2,10 SAY "===== ERP - MENU PRINCIPAL ====="
    @4,10 SAY "1 - CADASTRO"
    @5,10 SAY "2 - VENDAS"
    @6,10 SAY "3 - ESTOQUE"
    @7,10 SAY "4 - FINANCEIRO"
    @8,10 SAY "5 - RELATORIOS"
    @9,10 SAY "6 - BACKUP"
    @10,10 SAY "0 - SAIR"

    @12,10 SAY "Digite a opcao desejada: "
    INPUT TO NOPCAO

DO CASE
    CASE NOPCAO == 1 
        CADASTROS()
    CASE NOPCAO == 2
        MODULOVENDAS()
    CASE NOPCAO == 3 
        MENUESTOQUE()
    CASE NOPCAO == 4 
        MODULOEMCONSTRUCAO("FINANCEIRO")
    CASE NOPCAO == 5 
        MODULOEMCONSTRUCAO("RELATORIOS")
    CASE NOPCAO == 6
        MODULOEMCONSTRUCAO("BACKUP")
    CASE NOPCAO == 0
    RETURN .T.

    OTHERWISE
        ?"Opcao digitada é invalida, tente novamente!"
        INKEY (0)
    END CASE

RETURN .F.

PROCEDURE MODULOEMCONSTRUCAO(CMODULO)

    CLS
    ?"Modulo ", CMODULO
    ?
    ?"Este modulo esta em construcao, favor aguardar!"
    INKEY(0)

RETURN

    



   
