-------------------------------------------------------------------------
-- Arquivo   : unidade_controle.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Unidade de Controle do Show do Bitao.
--             Maquina de Moore com 12 estados, responsavel por gerar
--             os sinais de controle do fluxo de dados.
-------------------------------------------------------------------------
-- Observacao de projeto:
--   A saida r_DBIC foi associada apenas ao reset global para que o
--   detector de borda do botao Inicio-Confirmacao permaneca habilitado
--   nos estados que aguardam esse botao. Caso r_DBIC ficasse ativo
--   nesses estados, o pulso icPressionado nao seria produzido.
-------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes:
-- Gabriel Lemos Simao de Albuquerque T03 16906782
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689
-- Caio Augusto de Carvalho T03 15635587
-- Lucas de Sousa e Sousa T03 14543367
-- Arthur da Silva Pereira T02 14559361
-- Felipe Weffort de Macedo T02 17066652
-------------------------------------------------------------------------

entity unidade_controle is
    port(
        clock : in bit; -- entrada de clock
        reset : in bit; -- entrada de reset

        icPressionado : in bit; -- condicao: inicio-confirmacao pression.
        altPressionada : in bit; -- condicao: alguma alternativa pression.
        acerto : in bit; -- condicao: resposta certa
        usada : in bit; -- condicao: pergunta usada
        fim : in bit; -- condicao: fim de jogo

        r_DBIC : out bit; -- controle: reset DBIC
        r_DBA : out bit; -- controle: reset DBA
        r_RB : out bit; -- controle: reset RB
        e_RB : out bit; -- controle: enable RB
        r_CEnd : out bit; -- controle: reset CEnd
        e_CEnd : out bit; -- controle: enable CEnd
        r_used : out bit; -- controle: reset data_used RAMPerg
        w_used : out bit; -- controle: escrita data_used RAMPerg
        r_RD : out bit; -- controle: reset RD
        e_RD : out bit; -- controle: enable RD
        r_CRod : out bit; -- controle: reset CRod
        e_CRod : out bit; -- controle: enable CRod
        r_RPts : out bit; -- controle: reset RPts
        e_RPts : out bit; -- controle: enable RPts

        db_estado : out bit_vector(3 downto 0) -- debug: estado atual
    );
end entity unidade_controle;

architecture fluxo_controle of unidade_controle is

    -- Codificacao dos estados da maquina de Moore.
    constant INICIO_SISTEMA       : bit_vector(3 downto 0) := "0000";
    constant ESCOLHE_DIFICULD     : bit_vector(3 downto 0) := "0001";
    constant ESCOLHE_PERGUNTA     : bit_vector(3 downto 0) := "0010";
    constant VERIF_PERG_USADA     : bit_vector(3 downto 0) := "0011";
    constant TENTA_PROX_PERGUNTA  : bit_vector(3 downto 0) := "0100";
    constant ESCOLHE_ALTERNATIVA  : bit_vector(3 downto 0) := "0101";
    constant REGISTRA_ALTERNATIVA : bit_vector(3 downto 0) := "0110";
    constant COMPARA_ALTERNATIVA  : bit_vector(3 downto 0) := "0111";
    constant ATUALIZA_PONTOS      : bit_vector(3 downto 0) := "1000";
    constant VERIFICA_FIM         : bit_vector(3 downto 0) := "1001";
    constant INCREMENTA_RODADA    : bit_vector(3 downto 0) := "1010";
    constant MOSTRA_RESULTADO     : bit_vector(3 downto 0) := "1011";

    signal estado_atual   : bit_vector(3 downto 0) := INICIO_SISTEMA;
    signal proximo_estado : bit_vector(3 downto 0) := INICIO_SISTEMA;

begin

    ---------------------------------------------------------------------
    -- Parte sequencial: registrador de estado.
    -- Unica parte comportamental da unidade de controle.
    ---------------------------------------------------------------------
    atualiza_estado : process(clock, reset)
    begin
        if reset = '1' then
            estado_atual <= INICIO_SISTEMA;
        elsif clock'event and clock = '1' then
            estado_atual <= proximo_estado;
        end if;
    end process atualiza_estado;

    ---------------------------------------------------------------------
    -- Logica combinacional de proximo estado.
    ---------------------------------------------------------------------
    proximo_estado <=
        -- Estado inicial do sistema
        ESCOLHE_DIFICULD when (estado_atual = INICIO_SISTEMA and icPressionado = '1') else
        INICIO_SISTEMA   when (estado_atual = INICIO_SISTEMA) else

        -- Escolha e confirmacao da dificuldade
        ESCOLHE_PERGUNTA when (estado_atual = ESCOLHE_DIFICULD and icPressionado = '1') else
        ESCOLHE_DIFICULD when (estado_atual = ESCOLHE_DIFICULD) else

        -- Espera do comando para sortear/travar a pergunta
        VERIF_PERG_USADA when (estado_atual = ESCOLHE_PERGUNTA and icPressionado = '1') else
        ESCOLHE_PERGUNTA when (estado_atual = ESCOLHE_PERGUNTA) else

        -- Verificacao da flag de pergunta usada
        TENTA_PROX_PERGUNTA when (estado_atual = VERIF_PERG_USADA and usada = '1') else
        ESCOLHE_ALTERNATIVA when (estado_atual = VERIF_PERG_USADA) else

        -- Avanco para a proxima pergunta da memoria
        VERIF_PERG_USADA when (estado_atual = TENTA_PROX_PERGUNTA) else

        -- Espera da alternativa do jogador
        REGISTRA_ALTERNATIVA when (estado_atual = ESCOLHE_ALTERNATIVA and altPressionada = '1') else
        ESCOLHE_ALTERNATIVA  when (estado_atual = ESCOLHE_ALTERNATIVA) else

        -- Registro e comparacao da alternativa
        COMPARA_ALTERNATIVA when (estado_atual = REGISTRA_ALTERNATIVA) else
        ATUALIZA_PONTOS     when (estado_atual = COMPARA_ALTERNATIVA and acerto = '1') else
        VERIFICA_FIM        when (estado_atual = COMPARA_ALTERNATIVA) else

        -- Atualizacao de pontos e verificacao de fim
        VERIFICA_FIM      when (estado_atual = ATUALIZA_PONTOS) else
        MOSTRA_RESULTADO  when (estado_atual = VERIFICA_FIM and fim = '1') else
        INCREMENTA_RODADA when (estado_atual = VERIFICA_FIM) else

        -- Incremento de rodada
        ESCOLHE_PERGUNTA when (estado_atual = INCREMENTA_RODADA) else

        -- Resultado final ate o usuario iniciar nova partida
        ESCOLHE_DIFICULD when (estado_atual = MOSTRA_RESULTADO and icPressionado = '1') else
        MOSTRA_RESULTADO when (estado_atual = MOSTRA_RESULTADO) else

        -- Recuperacao para codificacoes invalidas
        INICIO_SISTEMA;

    ---------------------------------------------------------------------
    -- Logica combinacional de saidas da maquina de Moore.
    -- Sinais nao ativados em um estado permanecem em '0'.
    ---------------------------------------------------------------------

    -- Reset do detector do botao I-C: apenas no reset global para permitir
    -- que icPressionado seja detectado nos estados de espera.
    r_DBIC <= reset;

    -- Resets dos blocos do fluxo de dados.
    r_DBA <= '1' when (reset = '1' or
                       estado_atual = INICIO_SISTEMA or
                       estado_atual = ESCOLHE_DIFICULD) else '0';

    r_RB <= '1' when (reset = '1' or
                      estado_atual = INICIO_SISTEMA or
                      estado_atual = ESCOLHE_DIFICULD) else '0';

    r_CEnd <= '1' when (reset = '1' or
                        estado_atual = INICIO_SISTEMA) else '0';

    r_used <= '1' when (reset = '1' or
                        estado_atual = INICIO_SISTEMA or
                        estado_atual = ESCOLHE_DIFICULD) else '0';

    r_RD <= '1' when (reset = '1' or
                      estado_atual = INICIO_SISTEMA) else '0';

    r_CRod <= '1' when (reset = '1' or
                        estado_atual = INICIO_SISTEMA or
                        estado_atual = ESCOLHE_DIFICULD) else '0';

    r_RPts <= '1' when (reset = '1' or
                        estado_atual = INICIO_SISTEMA or
                        estado_atual = ESCOLHE_DIFICULD) else '0';

    -- Enables e escritas.
    e_CEnd <= '1' when (estado_atual = ESCOLHE_DIFICULD or
                        estado_atual = ESCOLHE_PERGUNTA or
                        estado_atual = TENTA_PROX_PERGUNTA) else '0';

    e_RD <= '1' when (estado_atual = ESCOLHE_DIFICULD) else '0';

    w_used <= '1' when (estado_atual = ESCOLHE_ALTERNATIVA) else '0';

    e_RB <= '1' when (estado_atual = REGISTRA_ALTERNATIVA) else '0';

    e_RPts <= '1' when (estado_atual = ATUALIZA_PONTOS) else '0';

    e_CRod <= '1' when (estado_atual = INCREMENTA_RODADA) else '0';

    -- Saida de depuracao.
    db_estado <= estado_atual;

end architecture fluxo_controle;
