-------------------------------------------------------------------------
-- Arquivo   : show_bitao.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Entidade topo do Show do Bitao.
--             Integra o fluxo de dados e a unidade de controle.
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

entity show_bitao is
    port(
        clock              : in  bit; -- entrada de clock
        reset              : in  bit; -- entrada de reset
        dificuldade        : in  bit; -- entrada de nivel de dificuldade
        inicio_confirmacao : in  bit; -- entrada de inicio-confirmacao
        alternativa        : in  bit_vector(3 downto 0); -- entrada de alternativas

        fim      : out bit; -- saida: fim de jogo
        pts_hex1 : out bit_vector(6 downto 0); -- saida: pontos HEX1
        pts_hex0 : out bit_vector(6 downto 0); -- saida: pontos HEX0

        db_altEscolhida : out bit_vector(3 downto 0); -- debug: altEscolhida
        db_resposta     : out bit_vector(3 downto 0); -- debug: resposta RAM
        db_numRodada    : out bit_vector(3 downto 0); -- debug: rodada atual
        db_ultRodada    : out bit_vector(3 downto 0); -- debug: ultima rodada
        db_pts_totais   : out bit_vector(7 downto 0); -- debug: pontos binarios
        db_estado       : out bit_vector(3 downto 0)  -- debug: estado atual
    );
end entity show_bitao;

architecture estrutural of show_bitao is

    ---------------------------------------------------------------------
    -- Sinais internos entre fluxo de dados e unidade de controle
    ---------------------------------------------------------------------
    signal s_icPressionado  : bit;
    signal s_altPressionada : bit;
    signal s_acerto         : bit;
    signal s_usada          : bit;
    signal s_fim            : bit; -- condicao interna: numRodada = ultRodada
    signal s_db_estado      : bit_vector(3 downto 0);

    signal s_r_DBIC : bit;
    signal s_r_DBA  : bit;
    signal s_r_RB   : bit;
    signal s_e_RB   : bit;
    signal s_r_CEnd : bit;
    signal s_e_CEnd : bit;
    signal s_r_used : bit;
    signal s_w_used : bit;
    signal s_r_RD   : bit;
    signal s_e_RD   : bit;
    signal s_r_CRod : bit;
    signal s_e_CRod : bit;
    signal s_r_RPts : bit;
    signal s_e_RPts : bit;

begin

    ---------------------------------------------------------------------
    -- Bloco de Fluxo de Dados
    ---------------------------------------------------------------------
    FD : entity work.fluxo_dados
        port map(
            clock              => clock,
            dificuldade        => dificuldade,
            inicio_confirmacao => inicio_confirmacao,
            alternativa        => alternativa,

            r_DBIC => s_r_DBIC,
            r_DBA  => s_r_DBA,
            r_RB   => s_r_RB,
            e_RB   => s_e_RB,
            r_CEnd => s_r_CEnd,
            e_CEnd => s_e_CEnd,
            r_used => s_r_used,
            w_used => s_w_used,
            r_RD   => s_r_RD,
            e_RD   => s_e_RD,
            r_CRod => s_r_CRod,
            e_CRod => s_e_CRod,
            r_RPts => s_r_RPts,
            e_RPts => s_e_RPts,

            icPressionado  => s_icPressionado,
            altPressionada => s_altPressionada,
            acerto         => s_acerto,
            usada          => s_usada,
            fim            => s_fim,

            pts_hex1 => pts_hex1,
            pts_hex0 => pts_hex0,

            db_altEscolhida => db_altEscolhida,
            db_resposta     => db_resposta,
            db_numRodada    => db_numRodada,
            db_ultRodada    => db_ultRodada,
            db_pts_totais   => db_pts_totais
        );

    ---------------------------------------------------------------------
    -- Bloco de Unidade de Controle
    ---------------------------------------------------------------------
    UC : entity work.unidade_controle
        port map(
            clock => clock,
            reset => reset,

            icPressionado  => s_icPressionado,
            altPressionada => s_altPressionada,
            acerto         => s_acerto,
            usada          => s_usada,
            fim            => s_fim,

            r_DBIC => s_r_DBIC,
            r_DBA  => s_r_DBA,
            r_RB   => s_r_RB,
            e_RB   => s_e_RB,
            r_CEnd => s_r_CEnd,
            e_CEnd => s_e_CEnd,
            r_used => s_r_used,
            w_used => s_w_used,
            r_RD   => s_r_RD,
            e_RD   => s_e_RD,
            r_CRod => s_r_CRod,
            e_CRod => s_e_CRod,
            r_RPts => s_r_RPts,
            e_RPts => s_e_RPts,

            db_estado => s_db_estado
        );

    ---------------------------------------------------------------------
    -- Saida externa de fim de jogo
    ---------------------------------------------------------------------
    -- A condicao interna s_fim fica ligada durante a ultima rodada
    -- (numRodada = ultRodada). Para a interface externa, o LED de fim
    -- deve ligar apenas quando a UC chega ao estado mostra_resultado (1011),
    -- isto e, apos a resposta da ultima rodada ter sido processada.
    fim <= '1' when s_db_estado = "1011" else '0';

    db_estado <= s_db_estado;

end architecture estrutural;
