-------------------------------------------------------------------------
-- Arquivo   : fluxo_dados.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Fluxo de Dados do Show do Bitao
--             Implementacao estrutural por instanciacao dos componentes
--             da biblioteca da Parte 1 e da memoria ram_quiz fornecida.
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

entity fluxo_dados is
    port(
        clock              : in  bit; -- entrada de clock
        dificuldade        : in  bit; -- entrada de nivel de dificuldade
        inicio_confirmacao : in  bit; -- entrada de inicio-confirmacao
        alternativa        : in  bit_vector(3 downto 0); -- entrada de alternativas

        r_DBIC : in bit; -- controle: reset DBIC
        r_DBA  : in bit; -- controle: reset DBA
        r_RB   : in bit; -- controle: reset RB
        e_RB   : in bit; -- controle: enable RB
        r_CEnd : in bit; -- controle: reset CEnd
        e_CEnd : in bit; -- controle: enable CEnd
        r_used : in bit; -- controle: reset data_used RAMPerg
        w_used : in bit; -- controle: escrita data_used RAMPerg
        r_RD   : in bit; -- controle: reset RD
        e_RD   : in bit; -- controle: enable RD
        r_CRod : in bit; -- controle: reset CRod
        e_CRod : in bit; -- controle: enable CRod
        r_RPts : in bit; -- controle: reset RPts
        e_RPts : in bit; -- controle: enable RPts

        icPressionado  : out bit; -- condicao: inicio-confirmacao pressionado
        altPressionada : out bit; -- condicao: alguma alternativa pressionada
        acerto         : out bit; -- condicao: resposta certa
        usada          : out bit; -- condicao: pergunta usada
        fim            : out bit; -- condicao e saida: fim de jogo

        pts_hex1 : out bit_vector(6 downto 0); -- saida: pontos HEX1
        pts_hex0 : out bit_vector(6 downto 0); -- saida: pontos HEX0

        db_altEscolhida : out bit_vector(3 downto 0); -- debug: altEscolhida
        db_resposta     : out bit_vector(3 downto 0); -- debug: resposta RAM
        db_numRodada    : out bit_vector(3 downto 0); -- debug: rodada atual
        db_ultRodada    : out bit_vector(3 downto 0); -- debug: ultima rodada
        db_pts_totais   : out bit_vector(7 downto 0)  -- debug: pontos binarios
    );
end entity fluxo_dados;

architecture estrutural of fluxo_dados is

    -- Sinais internos principais do fluxo de dados
    signal ativouAlt       : bit;
    signal altEscolhida    : bit_vector(3 downto 0);
    signal endereco        : bit_vector(5 downto 0);
    signal resposta        : bit_vector(3 downto 0);
    signal numRodada       : bit_vector(3 downto 0);
    signal ultRodada       : bit_vector(3 downto 0);
    signal pts_totais      : bit_vector(7 downto 0);
    signal soma            : bit_vector(7 downto 0);

    -- Sinais auxiliares para compatibilizar registrador_n de 1 bit
    signal dificuldade_vec       : bit_vector(0 downto 0);
    signal dif_selecionada_vec   : bit_vector(0 downto 0);
    signal dif_selecionada       : bit;

    -- Sinal auxiliar para estender numRodada de 4 para 8 bits
    signal numRodada_ext : bit_vector(7 downto 0);

    -- Saidas nao utilizadas diretamente
    signal fim_CEnd     : bit;
    signal fim_CRod     : bit;
    signal compAlt_gt   : bit;
    signal compAlt_lt   : bit;
    signal compRod_gt   : bit;
    signal compRod_lt   : bit;

begin

    ---------------------------------------------------------------------
    -- Logica combinatoria auxiliar
    ---------------------------------------------------------------------
    ativouAlt <= alternativa(3) or alternativa(2) or alternativa(1) or alternativa(0);

    dificuldade_vec(0) <= dificuldade;
    dif_selecionada    <= dif_selecionada_vec(0);

    numRodada_ext <= "0000" & numRodada;

    ---------------------------------------------------------------------
    -- Detectores de borda
    ---------------------------------------------------------------------
    DBIC : entity work.detectorborda
        port map(
            reset => r_DBIC,
            dado  => inicio_confirmacao,
            clk   => clock,
            pulso => icPressionado
        );

    DBA : entity work.detectorborda
        port map(
            reset => r_DBA,
            dado  => ativouAlt,
            clk   => clock,
            pulso => altPressionada
        );

    ---------------------------------------------------------------------
    -- Registrador da alternativa escolhida e comparador com resposta
    ---------------------------------------------------------------------
    RB : entity work.registrador_n
        generic map(
            dataSize => 4
        )
        port map(
            clk    => clock,
            reset  => r_RB,
            enable => e_RB,
            d      => alternativa,
            q      => altEscolhida
        );

    CompAlt : entity work.comparador_n
        generic map(
            dataSize => 4
        )
        port map(
            a      => altEscolhida,
            b      => resposta,
            a_gt_b => compAlt_gt,
            a_eq_b => acerto,
            a_lt_b => compAlt_lt
        );

    ---------------------------------------------------------------------
    -- Contador de endereco e memoria de perguntas
    ---------------------------------------------------------------------
    CEnd : entity work.contador_n
        generic map(
            module => 64
        )
        port map(
            reset  => r_CEnd,
            clk    => clock,
            enable => e_CEnd,
            fim    => fim_CEnd,
            q      => endereco
        );

    RAMPerg : entity work.ram_quiz
        port map(
            clk        => clock,
            write_used => w_used,
            reset_used => r_used,
            address    => endereco,
            data_resp  => resposta,
            data_used  => usada
        );

    ---------------------------------------------------------------------
    -- Registrador de dificuldade, mux de ultima rodada e contador de rodada
    ---------------------------------------------------------------------
    RD : entity work.registrador_n
        generic map(
            dataSize => 1
        )
        port map(
            clk    => clock,
            reset  => r_RD,
            enable => e_RD,
            d      => dificuldade_vec,
            q      => dif_selecionada_vec
        );

    MM : entity work.mux_n
        generic map(
            dataSize => 4
        )
        port map(
            e0  => "0111", -- modo facil: 8 rodadas, contador 0 ate 7
            e1  => "1111", -- modo dificil: 16 rodadas, contador 0 ate 15
            sel => dif_selecionada,
            s   => ultRodada
        );

    CRod : entity work.contador_n
        generic map(
            module => 16
        )
        port map(
            reset  => r_CRod,
            clk    => clock,
            enable => e_CRod,
            fim    => fim_CRod,
            q      => numRodada
        );

    CompRod : entity work.comparador_n
        generic map(
            dataSize => 4
        )
        port map(
            a      => ultRodada,
            b      => numRodada,
            a_gt_b => compRod_gt,
            a_eq_b => fim,
            a_lt_b => compRod_lt
        );

    ---------------------------------------------------------------------
    -- Somador e registrador de pontos
    ---------------------------------------------------------------------
    SPts : entity work.somador_n
        generic map(
            dataSize => 8
        )
        port map(
            a   => numRodada_ext,
            b   => pts_totais,
            cin => '1',
            sum => soma
        );

    RPts : entity work.registrador_n
        generic map(
            dataSize => 8
        )
        port map(
            clk    => clock,
            reset  => r_RPts,
            enable => e_RPts,
            d      => soma,
            q      => pts_totais
        );

    ---------------------------------------------------------------------
    -- Decodificadores para displays de sete segmentos
    ---------------------------------------------------------------------
    HEX1 : entity work.hexa7seg
        port map(
            hexa => pts_totais(7 downto 4),
            sseg => pts_hex1
        );

    HEX0 : entity work.hexa7seg
        port map(
            hexa => pts_totais(3 downto 0),
            sseg => pts_hex0
        );

    ---------------------------------------------------------------------
    -- Saidas de depuracao
    ---------------------------------------------------------------------
    db_altEscolhida <= altEscolhida;
    db_resposta     <= resposta;
    db_numRodada    <= numRodada;
    db_ultRodada    <= ultRodada;
    db_pts_totais   <= pts_totais;

end architecture estrutural;
