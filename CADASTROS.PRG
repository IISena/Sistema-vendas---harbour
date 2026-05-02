PROCEDURE CADASTROS()

    LOCAL NOPC 

    DO WHILE .T.
    CLS

        @2,10 SAY "========== CADASTROS =========="
        @4,10 SAY "1 - Cadastro de usuarios"
        @5,10 SAY "2 - Cadastro de clientes"
        @6,10 SAY "3 - Cadastro de produtos" 
        @7,10 SAY "4 - Cadastro de fornecedores"
        @8,10 SAY "0 - Voltar"

        @10,10 SAY "Digite a opcao desejada: "
        INPUT TO NOPC

      DO CASE
        CASE NOPC == 1
            IF CNIVELACESSO == "G"
            CADASTROUSUARIOS()
            ELSE
                @12,10 SAY "ACESSO NEGADO: Usuario nao tem permisao para acessar essa area!"
                INKEY(2)
            END IF
        CASE NOPC == 2
            CADASTROCLIENTES()
        CASE NOPC == 3 
            CADASTROPRODUTOS()
        CASE NOPC == 4
            CADASTROFORNECEDORES()
        CASE NOPC == 0
            EXIT
        OTHERWISE
            @12,10 SAY "Opcao invalida, tente novamente!"
            INKEY(1)
        END CASE
    
    END DO

RETURN 

PROCEDURE CADASTROUSUARIOS()
   LOCAL NOPCAO := 0
   
   CRIARUSUARIOS()

   USE usuarios SHARED

   IF ! FILE("usuarios.ntx")
    INDEX ON ID TO usuarios
   END IF

   SET INDEX TO usuarios

   DO WHILE .T.
    CLS
    @2,10 SAY "========== CADASTRO DE USUARIOS =========="
    @4,10 SAY "1 - Incluir usuarios"
    @5,10 SAY "2 - Lista de usuarios"
    @6,10 SAY "3 - Exlcuir usuario"
    @7,10 SAY "0 - Voltar"

    @9,10 SAY "Digite a opcao desejada: "
    INPUT TO NOPCAO

    DO CASE
        CASE NOPCAO == 1
            INCLUIRUSUARIO()
        CASE NOPCAO == 2
            LISTARUSUARIOS()
        CASE NOPCAO == 3
            EXCLUIRUSUARIO()
        CASE NOPCAO == 0
            USE
            EXIT
        END CASE
    END DO

RETURN

PROCEDURE CRIARUSUARIOS()

    IF ! FILE ("USUARIOS.DBF")
        
        DBCREATE("USUARIOS.DBF", ;
            {; 
            {"ID",     "N",4,0},;           
            {"NOME",   "C",30,0},;      
            {"LOGIN",  "C",15,0},;   
            {"SENHA",  "C",15,0},;
            {"NIVEL",  "C",1,0} ;   
        })

    USE USUARIOS EXCLUSIVE

    APPEND BLANK

    REPLACE ID WITH 1, NOME WITH "ADMIN", LOGIN WITH "ADMIN", SENHA WITH "123", NIVEL WITH "G"
    INDEX ON LOGIN TO USUARIOS
    USE
    END IF  


RETURN

PROCEDURE INCLUIRUSUARIO()

    LOCAL CNOME  := SPACE(30)
    LOCAL CLOGIN := SPACE(15)
    LOCAL CSENHA := SPACE(15)
    LOCAL CNIVEL := "O"
    LOCAL NNOVOID := 0

   IF ! USED() .OR. ALIAS() != "USER"
    USE USUARIOS SHARED NEW ALIAS USER
    SET INDEX TO USUARIOS
   END IF

   SELECT USER

   CLS

   @2,10 SAY "          ========== INCLUIR USUARIOS =========="

   USER ->(DBGOBOTTOM())
   NNOVOID := USER->ID +1

   @4,10 SAY "ID: " + ALLTRIM(STR(NNOVOID))
   @6,10 SAY "Digite seu nome completo: " GET CNOME PICT "@!"
   @7,10 SAY "Login (USUARIO): " GET CLOGIN PICT "@!"
   @8,10 SAY "Senha: " GET CSENHA
   @10,10 SAY "Nivel de acesso do usuario (G - GERENTE / O - OPERADOR): " GET CNIVEL PICT "@!" VALID CNIVEL $ "GO"
   READ

   IF LASTKEY() == 27 .OR. EMPTY(LOGIN)
    @12,10 SAY "Inclusao de usuario cancelada!"
    INKEY (2)
   RETURN
END IF

USER -> (DBSEEK(ALLTRIM(CLOGIN)))
IF USER -> (FOUND())
    @12,10 SAY "ERRO: Login ja cadastrado no sistema, tente outro!"
    INKEY(2)
RETURN
END IF

APPEND BLANK
IF RLOCK()
    REPLACE ID WITH NNOVOID
    REPLACE NOME WITH ALLTRIM(CNOME)
    REPLACE LOGIN WITH ALLTRIM(CLOGIN)
    REPLACE SENHA WITH ALLTRIM(CSENHA)
    REPLACE NIVEL WITH CNIVEL
    DBUNLOCK()

    @12,10 SAY "Usuario incluido com sucesso!"
ELSE
    @12,10 SAY "Não foi possivel incluir, tente novamente"
END IF

INKEY(0)

RETURN

PROCEDURE LISTARUSUARIOS()

    CLS
    ?        "========== LISTA DE USUARIOS =========="
    GO TOP
    
    DO WHILE ! EOF()
        ? ID, NOME, LOGIN
        SKIP   
    END DO

    ? "Pressione qualquer tecla para voltar..."
    INKEY(0)

RETURN

PROCEDURE EXCLUIRUSUARIO()

    LOCAL NID := 0
    LOCAL NREC := 0
    LOCAL CCONFIRMA := SPACE (3)

    CLS
    ?
    ?        "========== EXCLUIR USUARIO =========="
    ?
    ?"Digite o ID do usuario a ser excluido: "
    ACCEPT TO NID  
    NID := VAL(NID)

    SET ORDER TO 1
    SEEK NID

    IF ! FOUND()
        ?
        ?"Usuario nao encontrado!"
        INKEY(0)
        RETURN
    END IF

    NREC := RECNO()
    
    ?
    ?"NOME :", NOME
    ?"LOGIN:", LOGIN      
    ?
    ? "Tem certeza que deseja excluir este usuario? (SIM/NAO): "
    ACCEPT TO CCONFIRMA

    CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))

    GOTO NREC

    IF CCONFIRMA == "SIM"
    
    IF RLOCK()
        DELETE
        UNLOCK
        ?
        ? "Usuario excluido com sucesso!"
    ELSE
        ?
        ? "Nao foi possivel excluir o usuario, tente novamente!"
    END IF

ELSE
    ?
    ? "Operacao cancelada!"
END IF  

INKEY(0)

RETURN


PROCEDURE CRIARCLIENTES()
    
    IF ! FILE("CLIENTES.DBF")
        DBCREATE("CLIENTES.DBF", {;
            {"ID", "N",4,0},;           
            {"NOME", "C",40,0},;      
            {"CPF_CNPJ", "C",15,0},;   
            {"TELEFONE", "C",15,0},;
            {"ATIVO", "L",1,0};  
        })

    USE CLIENTES
    INDEX ON ID TO CLIENTES
    USE

END IF

RETURN

PROCEDURE CADASTROCLIENTES()

    LOCAL NOPCAO := 0

    CRIARCLIENTES()
    USE CLIENTES SHARED
    SET INDEX TO CLIENTES.NTX
    SET ORDER TO 1

    DO WHILE .T.
        CLS
        @2,10 SAY "========== CADASTRO DE CLIENTES =========="
        @4,10 SAY "1 - Incluir cliente"
        @5,10 SAY "2 - Lista de clientes"
        @6,10 SAY "3 - Alterar cliente"
        @7,10 SAY "4 - Excluir cliente"
        @9,10 SAY "0 - Voltar"

        @11,10 SAY "Digite a opcao desejada: "
        INPUT TO NOPCAO
        
        DO CASE 
            CASE NOPCAO == 1
                INCLUIRCLIENTE()
            CASE NOPCAO == 2
                LISTARCLIENTES()
            CASE NOPCAO == 3
                ALTERARCLIENTE()
            CASE NOPCAO == 4
                EXCLUIRCLIENTE()
            CASE NOPCAO == 0
                EXIT
        END CASE

    END DO

RETURN

PROCEDURE INCLUIRCLIENTE()

    LOCAL NID := 0 
    LOCAL CNOME := SPACE(40)
    LOCAL CDOC := SPACE(15)
    LOCAL CTELEFONE := SPACE(15)

    CLS

    ?          "========== INCLUIR CLIENTE =========="
    ?

    APPEND BLANK   
    
    NID := LASTREC()
    REPLACE ID WITH NID

    ? "Digite seu nome: "
    ACCEPT TO CNOME
    REPLACE NOME WITH ALLTRIM(CNOME)

    ? "Digite seu CPF ou CNPJ: "
    ACCEPT TO CDOC
    REPLACE CPF_CNPJ WITH ALLTRIM(CDOC)

    ? "Digite seu telefone: "
    ACCEPT TO CTELEFONE
    REPLACE TELEFONE WITH ALLTRIM(CTELEFONE)

    REPLACE ATIVO WITH .T.

    ?
    ? "Cliente cadastrado com sucesso!"
    INKEY(0)

RETURN

PROCEDURE LISTARCLIENTES()
    
    CLS
    ?          "========== LISTA DE CLIENTES =========="
    ?
    ?"ID     NOME                                        TELEFONE"
    ?

    GO TOP

    DO WHILE ! EOF()
        ? ;
            STR(ID, 4),;
            PADR( NOME,35),;
            TELEFONE
        SKIP
END DO

    ?
    ? "Pressione qualquer tecla para voltar..."
    INKEY(0)

RETURN
    
PROCEDURE EXCLUIRCLIENTE()

    LOCAL NID := 0
    LOCAL NREC := 0
    LOCAL CCONFIRMA := SPACE(3)

    CLS
    ?
    ?          "========== EXCLUIR CLIENTE =========="
    ?
    ?"Digite o ID do cliente a ser excluido: "
    ACCEPT TO NID
    NID := VAL(NID)

    SET ORDER TO 1
    SEEK NID

    IF ! FOUND()
        ?
        ?"Cliente nao encontrado!"
        INKEY(0)
    RETURN
END IF

NREC := RECNO()

?
?"Nome: ", NOME
?"Telefone", TELEFONE
?
?"Deseja confirmar a exclusao deste cliente? (SIM/NAO): "
ACCEPT TO CCONFIRMA
CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))

GOTO NREC

IF CCONFIRMA == "SIM"

IF RLOCK()
    DELETE
    UNLOCK
    ?
    ? "Cliente excluido com sucesso!"
ELSE
    ?
    ?"Não foi possivel bloquear o registro, tente novamente!"
END IF

ELSE
    ?
    ?"Operacao cancelada!"
END IF

INKEY(0)

RETURN

PROCEDURE ALTERARCLIENTE()

    LOCAL NID := 0
    LOCAL NREC := 0
    LOCAL CNOME := SPACE(40)
    LOCAL CDOC := SPACE(15)
    LOCAL CTELEFONE := SPACE(15)

    CLS
    ?
    ?"          ========== ALTERAR CLIENTE =========="
    ?
    ?"Informe o ID do cliente a ser alterado: "
    ACCEPT TO NID
    NID := VAL(NID)
    
    SET ORDER TO 1
    SEEK NID

    IF ! FOUND()
        ?
        ?"Cliente nao encontrado!"
        INKEY(0)
    RETURN
END IF

NREC := RECNO()

CNOME := NOME
CDOC := CPF_CNPJ
CTELEFONE := TELEFONE

?
?"Nome (" + CNOME +"): "
ACCEPT TO CNOME
IF ! EMPTY(ALLTRIM(CNOME))
    CNOME := ALLTRIM(CNOME)
ELSE
    CNOME := NOME
END IF

?
?"CPF/CNPJ (" + CDOC + "): "
ACCEPT TO CDOC
IF ! EMPTY (ALLTRIM(CDOC))
    CDOC := ALLTRIM(CDOC)
ELSE
    CDOC := CPF_CNPJ
END IF

?
?"Telefone (" + CTELEFONE + "): "
ACCEPT TO CTELEFONE
IF ! EMPTY (ALLTRIM(CTELEFONE))
    CTELEFONE := ALLTRIM(CTELEFONE)
ELSE
    CTELEFONE := TELEFONE
END IF

GOTO NREC

IF RLOCK()
    REPLACE;
        NOME WITH CNOME, ;
        CPF_CNPJ WITH CDOC,;
        TELEFONE WITH CTELEFONE
    
    UNLOCK

    ?
    ?"Dados do cliente alterados com sucesso!"
ELSE
    ?
    ?"Não foi possivel atualizar o registro desse cliente!"
END IF

INKEY(0)

RETURN
   
PROCEDURE CADASTROPRODUTOS()

    LOCAL NOPCAO := 0

    CRIARPRODUTOS()

    USE PRODUTOS SHARED

    IF FILE("PRODUTOS.NTX")
        SET INDEX TO PRODUTOS
    END IF
    
DO WHILE .T.

    CLS
    @2,10 SAY "          ========== CADASTRO DE PRODUTOS =========="
    @4,10 SAY "1 - Incluir produto"
    @5,10 SAY "2 - Listar produtos"
    @6,10 SAY "3 - Alterar produto"
    @7,10 SAY "4 - Excluir produto"
    @8,10 SAY "0 - Voltar"

    @10,10 SAY "Digite a opcao desejada: "
    INPUT TO NOPCAO

    DO CASE
        CASE NOPCAO == 1
            INCLUIRPRODUTO()
        CASE NOPCAO == 2
            LISTARPRODUTOS()
        CASE NOPCAO == 3
            ALTERARPRODUTO()
        CASE NOPCAO == 4
            EXCLUIRPRODUTO()
        CASE NOPCAO == 0
            USE
            EXIT
        OTHERWISE
            ?"Opcao invalida!"
            INKEY(0)
    END CASE
END DO        

RETURN

PROCEDURE CRIARPRODUTOS()
LOCAL AESTRUTURA := {}

IF ! FILE("PRODUTOS.DBF")

    AAdd(AESTRUTURA,{"ID",           "N",5,0})
    AAdd(AESTRUTURA,{"DESCRICAO",    "C",50,0})
    AAdd(AESTRUTURA,{"PRECO",        "N",10,2})
    AAdd(AESTRUTURA,{"ESTOQUE",      "N",10,0})
    AAdd(AESTRUTURA,{"FORNID",       "N",5,0})
    AAdd(AESTRUTURA,{"ATIVO",        "L",1,0})

    DBCREATE("PRODUTOS.DBF", AESTRUTURA)

    USE PRODUTOS EXCLUSIVE
    INDEX ON ID TAG ID
    USE
END IF

RETURN

PROCEDURE INCLUIRPRODUTO()

    LOCAL NIDFORNECEDOR := 0
    LOCAL CID := SPACE (5)
    LOCAL CDESCRICAO := SPACE(40)
    LOCAL NPRECO := 0
    LOCAL NESTOQUE := 0
    LOCAL NNOVOID := 0

    CLS
    ?          "========== INCLUIR PRODUTO =========="
    ?
    
    IF ! FILE("FORNECEDORES.DBF")
        ?"ERRO: Arquivo de fornecedores nao encontrado"
        INKEY(0)
    RETURN
END IF

USE FORNECEDORES SHARED NEW ALIAS FORN
SET INDEX TO FORNECEDORES
SET ORDER TO 1

ACCEPT "Digite o ID do fornecedor para cadastrar o produto: " TO CID
NIDFORNECEDOR := VAL(CID)

FORN ->(DBSEEK(NIDFORNECEDOR))

IF ! FORN ->(FOUND())
    ?
    ?"ERRO: Id de fornecedor nao encontrado!"
    ?"Cadastre o fornecedor antes de de incluir o produto!"
    INKEY(0)
    FORN ->(DBCLOSEAREA())
RETURN
END IF

?"Fornecedor escolhido para vinculacao do produto: ", FORN->NOME
?
ACCEPT "Descricao do produto: " TO CDESCRICAO
ACCEPT "Preco: " TO NPRECO
ACCEPT "Estoque inicial: " TO NESTOQUE

IF ! USED() .OR. ALIAS() != "PRODUTOS"
    SELECT 0
    USE PRODUTOS SHARED NEW ALIAS PROD
    SET INDEX TO PRODUTOS
ELSE
    SELECT PRODUTOS
END IF

GO BOTTOM
NNOVOID := ID + 1
IF NNOVOID <= 0
    NNOVOID := 1
END IF

APPEND BLANK

IF RLOCK()
    REPLACE ID WITH NNOVOID
    REPLACE DESCRICAO WITH CDESCRICAO
    REPLACE PRECO WITH VAL(NPRECO)
    REPLACE ESTOQUE WITH VAL(NESTOQUE)
    REPLACE FORNID WITH NIDFORNECEDOR
    REPLACE ATIVO WITH .T.

    DBUNLOCK()
    ?
    ?"Produto ID" + ALLTRIM(STR(NNOVOID)) + " inlcuido com sucesso!"
ELSE
    ?"ERRO: Nao foi possivel incluir o produto!"
END IF

FORN ->(DBCLOSEAREA())

INKEY(0)

RETURN

RETURN

PROCEDURE LISTARPRODUTOS()

    CLS
    ?"          ========== LISTA DE PRODUTOS =========="
    ?
    ?"ID === DESCRICAO ========================= PRECO === ESTOQUE"
    ?"------------------------------------------------------------"
    ?

    IF ! USED()
        USE PRODUTOS SHARED
    END IF

    GO TOP

    DO WHILE ! EOF()

    IF ATIVO 
    ?? PadR( Str(ID,3), 4 ) 
    ?? PadR( DESCRICAO, 30 ) 
    ?? PadL( Transform(PRECO,"@E 999,999.99"), 12 )
    ?? PadL( Str(ESTOQUE,5), 10 )
    ?
    END IF
     SKIP

ENDDO

?
?"Fim da listagem..."
INKEY(0)

RETURN

PROCEDURE EXCLUIRPRODUTO()

    LOCAL NID := 0
    LOCAL NREC := 0
    LOCAL CCONFIRMA := SPACE(3)

    CLS

    ?"          ========== EXCLUIR PRODUTO =========="
    ?
    ?"Informe o ID do produto que deseja excluir: "
    ACCEPT TO NID
    NID := VAL(NID)

    SEEK NID

IF ! FOUND()
        ?
        ?"Produto nao encontrado!"
        INKEY (0)
    RETURN

END IF

NREC := RECNO()

?
?"Descricao: ", DESCRICAO
?"Preco:     ", PRECO
?"Estoque:   ", ESTOQUE
?
?"Deseja confirmar a exclusao? (SIM/NAO): "

ACCEPT TO CCONFIRMA
CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))

GOTO NREC

IF CCONFIRMA == "SIM"

    IF RLOCK()
       DELETE
       DBUNLOCK()
       ?
       ?"Produto excluido com sucesso!"
    ELSE
        ?
        ?"Registro em uso, tente novamente!"
    
    END IF

ELSE
    ?
    ?"Exclusao de produto cancelada!"
END IF
INKEY(0)

PROCEDURE ALTERARPRODUTO()

    LOCAL NID := 0
    LOCAL NREC := 0
    LOCAL CCONFIRMA := SPACE(3)

    LOCAL CDESCRICAO := SPACE(40)
    LOCAL CPRECO := SPACE(15)
    LOCAL CESTOQUE := SPACE(10)

    LOCAL NPRECO := 0
    LOCAL NESTOQUE := 0

    CLS

    ?"          ========== ALTERAR PRODUTO =========="
    ?
    ?"Informe o ID do produto que deseja alterar: "
    ACCEPT TO NID
    NID := VAL(NID)

    SET ORDER TO 1
    SEEK NID

    IF ! FOUND()
        ?
        ?"Produto nao encontrado, tente novamente!"
        INKEY(0)
        RETURN
    END IF

NREC := RECNO()

CDESCRICAO := DESCRICAO
CPRECO := PRECO
CESTOQUE := ESTOQUE

CLS

?"          ========== ALTERAR PRODUTO =========="
?
?"Descricao atual do produto: ", DESCRICAO
?"Preco atual do produto: ", PRECO
?"Estoque atual do produto: ", ESTOQUE
?
?"Digite os novos dados para o produto (Caso queira manter um dos dado pressione ENTER para pular):"
?

@14,2 SAY "Digite a nova descricao: "
ACCEPT TO CDESCRICAO

@15,2 SAY "Digite o novo preco: "
ACCEPT TO CPRECO

@16,2 SAY "Digite a nova quantidade de estoque: "
ACCEPT TO CESTOQUE

IF EMPTY(ALLTRIM(CDESCRICAO))
    CDESCRICAO := DESCRICAO
END IF

IF EMPTY(ALLTRIM(CPRECO))
    CPRECO := PRECO
ELSE
    NPRECO := VAL(CPRECO)
END IF

IF EMPTY(ALLTRIM(CESTOQUE))
    NESTOQUE := ESTOQUE
ELSE
    NESTOQUE := VAL(CESTOQUE)
END IF

?
?"Deseja confirmar a alteracao? (SIM/NAO): "
ACCEPT TO CCONFIRMA
CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))

GOTO NREC

IF CCONFIRMA == "SIM"

    IF RLOCK()
       REPLACE ;
        DESCRICAO WITH CDESCRICAO,;
        PRECO WITH NPRECO,;
        ESTOQUE WITH NESTOQUE
       DBUNLOCK()
       ?
       ?"Produto alterado com sucesso!"
       INKEY(0)
    ELSE
        ?
        ?"Registro em uso, tente novamente!"
    END IF

    ELSE
        ?
        ?"Alteracao de produto cancelada!"
    END IF
    INKEY (0)
  
RETURN

    
RETURN

PROCEDURE CADASTROFORNECEDORES()
    
    LOCAL NOPCAO := 0

    CRIARFORNECEDORES()

    USE FORNECEDORES SHARED
    SET INDEX TO FORNECEDORES
    SET ORDER TO 1

    DO WHILE .T.

    CLS
    
    @2,10 SAY "          ========== CADASTRO DE FORNECEDORES =========="
    @4,10 SAY "1 - Incluir fornecedores"
    @5,10 SAY "2 - Listar fornecedores"
    @6,10 SAY "3 - Alterar fornecedores"
    @7,10 SAY "4 - Excluir fornecedores"
    @8,10 SAY "0 - Voltar"

    @10,10 SAY "Digite a opcao desejada: "
    INPUT TO NOPCAO

    DO CASE
        CASE NOPCAO == 1
            INCLUIRFORNECEDORES()
        CASE NOPCAO == 2  
            LISTARFORNECEDORES()
        CASE NOPCAO == 3
            ALTERARFORNECEDORES()
        CASE NOPCAO == 4
            EXCLUIRFORNECEDORES()
        CASE NOPCAO == 0
            USE
            EXIT
        OTHERWISE
            ?"Opcao digitada é invalida!"
            INKEY(0)
        END CASE
    END DO

RETURN

PROCEDURE CRIARFORNECEDORES()

    IF ! FILE("FORNECEDORES.DBF")
        DBCREATE("FORNECEDORES.DBF", {;
        {"ID",       "N",5,0},;
        {"NOME",     "C",40,0},;
        {"CNPJ",     "C",18,0},;
        {"TELEFONE", "C",20,0},;
        {"ATIVO",    "L",1,0};
    })

    USE FORNECEDORES
    INDEX ON ID TO FORNECEDORES
    USE
    END IF

RETURN

PROCEDURE INCLUIRFORNECEDORES()

    LOCAL NNOVOID := LASTREC() + 1
    LOCAL CNOME := SPACE(40)
    LOCAL CCNPJ := SPACE(18)
    LOCAL CTELEFONE := SPACE(20)

    CLS

    ?"          ========== INCLUIR FORNECEDOR =========="
    ?
    ACCEPT "Informe o nome: " TO CNOME
    ACCEPT "Informe o CNPJ: " TO CCNPJ
    ACCEPT "Informe o telefone: " TO CTELEFONE

    APPEND BLANK

    IF RLOCK()
        REPLACE;
            ID WITH NNOVOID,;
            NOME WITH ALLTRIM(CNOME),;
            CNPJ WITH ALLTRIM(CCNPJ),;
            TELEFONE WITH ALLTRIM(CTELEFONE),;
            ATIVO WITH .T.
    DBUNLOCK()
    ?
    ?"Fornecedor cadastrado com sucesso!"
    ELSE
    ?
    ?"Nao foi possivel concluir o registro, tente novamente!"
    END IF
    INKEY(0)

RETURN

PROCEDURE LISTARFORNECEDORES()

    CLS

    ?"          ========== LISTA DE FORNECEDORES ========="
    ?
    ?"ID === NOME ========================================= CNPJ ================= TELEFONE"
    ?"-------------------------------------------------------------------------------------"
    ?

    GO TOP
    
    DO WHILE ! EOF()

        IF ATIVO
            ?? PADL(STR(ID, 5),5) + " "
            ?? PADR(NOME, 35)
            ?? PADR(CNPJ, 20)
            ?? PADR( TELEFONE, 20)
            ?
        END IF
        SKIP
    END DO

    ?
    ?"Fim da listagem!"
    INKEY(0)

RETURN

PROCEDURE ALTERARFORNECEDORES()

    LOCAL NID := 0
    LOCAL NREC := 0 

    LOCAL CNOME := SPACE(40)
    LOCAL CCNPJ := SPACE(18)
    LOCAL CTELEFONE := SPACE(20)
    LOCAL CCONFIRMA := SPACE(3)

    CLS

    ?"          ========== ALTERAR FORNECEDOR =========="
    ?
    ACCEPT "Digite o Id do fornecedor a ser alterado: " TO NID
    NID := VAL(NID)

    SEEK NID

    IF ! FOUND()
        ?"Fornecedor nao encontrado, tente novamente!"
        INKEY(0)
        RETURN
    END IF

    NREC := RECNO()

    CLS
    ?"          ========== ALTERAR FORNECEDOR =========="
    ?
    ?"Ultimos dados informados:"
    ? 
    ?"NOME: ", NOME
    ?"CNPJ: ", CNPJ
    ?"TELEFONE: ", TELEFONE
    ?
    ?"Informe os novos dados para atualizacao do cadastro."
    ?"Caso algum dado permaneca igual, pressione ENTER para pular."
    ?
    
    ACCEPT "Nome: " TO CNOME
    ACCEPT "CNPJ: " TO CCNPJ
    ACCEPT "Telefone: " TO CTELEFONE

    IF EMPTY(ALLTRIM(CNOME))
        CNOME := NOME
    END IF

    IF EMPTY(ALLTRIM(CCNPJ))
        CCNPJ := CNPJ
    END IF

    IF EMPTY(ALLTRIM(CTELEFONE))
        CTELFONE := TELEFONE
    END IF

    ACCEPT "Deseja confirmar a alteracao? (SIM/NAO): " TO CCONFIRMA
    CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))

    GOTO NREC

    IF CCONFIRMA == "SIM"
        RLOCK()
            REPLACE;
                NOME WITH CNOME,;
                CNPJ WITH CCNPJ,;
                TELEFONE WITH CTELEFONE
        DBUNLOCK()
            ?
            ?"Fornecedor alterado com sucesso!"
    ELSE
        ?
        ?"Alteracao cancelada!"
    END IF
    INKEY(0)

RETURN

PROCEDURE EXCLUIRFORNECEDORES()

    LOCAL NID := 0
    LOCAL NREC := 0
    LOCAL CCCONFIRMA := SPACE(3)

    CLS

    ?"          ========== EXCLUIR FORNECEDOR =========="
    ?
    ACCEPT "Informe o ID do fornecedor que deseja excluir: " TO NID
    NID := VAL(NID)

    SEEK NID

    IF ! FOUND()
    ?
    ?"Fornecedor nao encontrado, tente novamente!"
    INKEY(0)
    END IF

   NREC := RECNO()

   ?"Dados do fornecedor: ", ID
   ?"Nome: ", NOME
   ?"CNPJ: ", CNPJ
   ?"Telefone: ", TELEFONE
   ?
   ACCEPT "Deseja confirmar a exclusao deste fornecedor? (SIM/NAO): " TO CCONFIRMA
   CCONFIRMA := UPPER(ALLTRIM(CCONFIRMA))

   GOTO NREC

   IF CCONFIRMA == "SIM"
    IF RLOCK()
    DELETE
    DBUNLOCK()
    ?
    ?"Fornecedor excluido com sucesso!"
   END IF

ELSE
    ?
    ?"Exclusao cancelada, tente novamente!"
END IF
    INKEY(0)

RETURN
   
FUNCTION TELALOGIN()

    LOCAL CLOGIN := SPACE(15)
    LOCAL CSENHA := SPACE(10)
    LOCAL NTENTATIVAS := 0
    LOCAL LLOGADO := .F.

    PUBLIC CUSUARIOLOGADO := ""
    PUBLIC CNIVELACESSO   := ""

    CRIARUSUARIOS()

    USE USUARIOS SHARED NEW ALIAS USER
    SET INDEX TO USUARIOS

    DO WHILE NTENTATIVAS < 3

        @5,30 SAY "Empresa GFSena LTDA - LOGIN"
        @6,30 SAY "---------------------------"
        @8,30 SAY "LOGIN: " GET CLOGIN PICT "@!"
        @9,30 SAY "SENHA: " GET CSENHA
        
        READ

        IF LASTKEY() == 27
            EXIT
        END IF

        USER ->(DBSEEK(ALLTRIM(CLOGIN)))

        IF USER->(FOUND()) .AND. ALLTRIM(USER->SENHA) == ALLTRIM(CSENHA)
            CUSUARIOLOGADO := USER->NOME
            CNIVELACESSO   := USER->NIVEL
            LLOGADO := .T.
            EXIT
        ELSE
            NTENTATIVAS++
            @11,30 SAY "Login ou senha invalidos!"
            @12,30 SAY "Tentativa " + ALLTRIM(STR(NTENTATIVAS)) + " de 3"
            INKEY(2)
            CLOGIN := SPACE(15)
            CSENHA := SPACE(15)
        END IF
    END DO

    USER ->(DBCLOSEAREA())

    IF ! LLOGADO
        CLS
        @10,30 SAY "Acesso negado!"
        INKEY(2)
    END IF

RETURN LLOGADO

RETURN
            
    

    