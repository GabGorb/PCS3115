------------------------------------------------------------------------
-- Arquivo: registrador_n.vhd
-- Projeto: Show do Bitão - PCS3115 - Sistemas Digitais I
------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652  
------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
entity registrador_n is
    generic(
        dataSize : natural := 8
    );
    port(
        clk    : in  bit; -- entrada de clock
        reset  : in  bit; -- clear assincrono
        enable : in  bit; -- write enable
        d      : in  bit_vector(dataSize-1 downto 0); -- entrada
        q      : out bit_vector(dataSize-1 downto 0)  -- saida
    );
end entity registrador_n;


architecture comportamental of registrador_n is
begin

    process(clk, reset)
    begin
        if reset = '1' then
            q <= (others => '0');

        elsif clk'event and clk = '1' then
            if enable = '1' then
                q <= d;
            end if;
        end if;
    end process;

end architecture comportamental;-------------------------------------------------------------------------
-- Arquivo   : mux_n.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Multiplexador 2x1 parametrizavel de n bits
--             Quando sel = '0', s recebe e0
--             Quando sel = '1', s recebe e1
------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652  
-------------------------------------------------------------------------

entity mux_n is
    generic(
        dataSize : natural := 8
    );
    port(
        e0  : in  bit_vector(dataSize-1 downto 0); -- entrada de dados 0
        e1  : in  bit_vector(dataSize-1 downto 0); -- entrada de dados 1
        sel : in  bit;                             -- sinal de selecao
        s   : out bit_vector(dataSize-1 downto 0)  -- saida de dados
    );
end entity mux_n;


architecture fluxo_dados of mux_n is
begin

    -- Implementacao em fluxo de dados:
    -- Para cada bit, a saida recebe e0 quando sel = '0'
    -- e recebe e1 quando sel = '1'.
    gen_mux : for i in 0 to dataSize-1 generate
    begin
        s(i) <= (e0(i) and (not sel)) or (e1(i) and sel);
    end generate gen_mux;

end architecture fluxo_dados;
-- Arquivo   : comparador_n.vhd
-- Projeto   : Show do Bitão (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652  
-------------------------------------------------------------------------
-- Descricao : Comparador de magnitude de n bits
-------------------------------------------------------------------------

library ieee;
use ieee.numeric_bit.all;

entity comparador_n is
    generic(
        dataSize : natural := 8
    );
    port(
        a      : in  bit_vector(dataSize-1 downto 0);
        b      : in  bit_vector(dataSize-1 downto 0);
        a_gt_b : out bit;
        a_eq_b : out bit;
        a_lt_b : out bit
    );
end entity comparador_n;

architecture fluxo_dados of comparador_n is
begin

    a_gt_b <= '1' when unsigned(a) > unsigned(b) else '0';
    a_eq_b <= '1' when unsigned(a) = unsigned(b) else '0';
    a_lt_b <= '1' when unsigned(a) < unsigned(b) else '0';

end architecture fluxo_dados;-------------------------------------------------------------------------
-- Arquivo   : contador_n.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Contador crescente parametrizavel por modulo
--             Conta de 0 ate module-1 e depois retorna para 0
--             Reset assincrono ativo em '1'
--             Enable ativo em '1'
--             Saida fim = '1' quando q = module-1
-------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652 
-------------------------------------------------------------------------

library ieee;
use ieee.numeric_bit.all;
use ieee.math_real.all;

entity contador_n is
    generic(
        module : natural := 4
    );
    port(
        reset  : in  bit; -- entrada de reset assincrono
        clk    : in  bit; -- entrada de clock
        enable : in  bit; -- entrada de controle de ativacao de contagem
        fim    : out bit; -- saida de fim de contagem
        q      : out bit_vector(natural(ceil(log2(real(module))))-1 downto 0)
                 -- saida com o valor da contagem
    );
end entity contador_n;


architecture comportamental of contador_n is

    constant largura : natural := natural(ceil(log2(real(module))));

    signal contagem : unsigned(largura-1 downto 0) := (others => '0');

    constant limite : unsigned(largura-1 downto 0) :=
        to_unsigned(module-1, largura);

begin

    processo_contagem : process(clk, reset)
    begin
        if reset = '1' then
            contagem <= (others => '0');

        elsif rising_edge(clk) then
            if enable = '1' then
                if contagem = limite then
                    contagem <= (others => '0');
                else
                    contagem <= contagem + 1;
                end if;
            end if;
        end if;
    end process processo_contagem;

    q <= bit_vector(contagem);

    fim <= '1' when contagem = limite else '0';

end architecture comportamental;
-------------------------------------------------------------------------
-- Arquivo   : somador_n.vhd
-- Projeto   : Show do Bitão (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Somador binario parametrizavel de n bits
--             Realiza sum = a + b + cin
--             Nao possui saida de carry out
-------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652  
-------------------------------------------------------------------------

entity somador_n is
    generic(
        dataSize : natural := 8
    );
    port(
        a   : in  bit_vector(dataSize-1 downto 0); -- entrada de dados A
        b   : in  bit_vector(dataSize-1 downto 0); -- entrada de dados B
        cin : in  bit;                             -- carry in
        sum : out bit_vector(dataSize-1 downto 0)  -- soma A + B + Cin
    );
end entity somador_n;


architecture fluxo_dados of somador_n is

    -- Vetor interno de carries.
    -- carry(0) recebe cin.
    -- carry(dataSize) seria o carry out final, mas nao e usado como saida.
    signal carry : bit_vector(dataSize downto 0);

begin

    carry(0) <= cin;

    -- Somador ripple-carry formado por dataSize somadores completos de 1 bit
    gen_somador : for i in 0 to dataSize-1 generate
    begin

        -- Soma de 1 bit:
        -- sum(i) = a(i) xor b(i) xor carry(i)
        sum(i) <= a(i) xor b(i) xor carry(i);

        -- Carry para o proximo bit:
        -- carry(i+1) = ab + a.carry + b.carry
        carry(i+1) <= (a(i) and b(i)) or
                      (a(i) and carry(i)) or
                      (b(i) and carry(i));

    end generate gen_somador;

end architecture fluxo_dados;-------------------------------------------------------------------------
-- Arquivo   : hexa7seg.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Decodificador de nibble hexadecimal para display de
--             sete segmentos em anodo comum, com logica negativa.
--
-- Mapeamento dos bits de sseg:
--   sseg(0) = segmento superior
--   sseg(1) = segmento superior direito
--   sseg(2) = segmento inferior direito
--   sseg(3) = segmento inferior
--   sseg(4) = segmento inferior esquerdo
--   sseg(5) = segmento superior esquerdo
--   sseg(6) = segmento central
--
-- Como a logica e active-low:
--   '0' acende o segmento
--   '1' apaga o segmento
-------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652 
-------------------------------------------------------------------------

entity hexa7seg is
    port(
        hexa : in  bit_vector(3 downto 0); -- entrada: nibble hexadecimal
        sseg : out bit_vector(6 downto 0)  -- saida: display de 7 segmentos
    );
end entity hexa7seg;


architecture fluxo_dados of hexa7seg is
begin

    with hexa select
        sseg <= "1000000" when "0000", -- 0
                "1111001" when "0001", -- 1
                "0100100" when "0010", -- 2
                "0110000" when "0011", -- 3
                "0011001" when "0100", -- 4
                "0010010" when "0101", -- 5
                "0000010" when "0110", -- 6
                "1111000" when "0111", -- 7
                "0000000" when "1000", -- 8
                "0010000" when "1001", -- 9
                "0001000" when "1010", -- A
                "0000011" when "1011", -- b
                "1000110" when "1100", -- C
                "0100001" when "1101", -- d
                "0000110" when "1110", -- E
                "0001110" when others; -- F

end architecture fluxo_dados;
-------------------------------------------------------------------------
-- Arquivo   : detectorborda.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Detector de borda de subida de 1 bit
--             Gera um pulso de um ciclo de clock quando dado sobe de 0 para 1
--             Implementado estruturalmente com dois registradores de 1 bit
-------------------------------------------------------------------------
-- Grupo: T2G04
-- Integrantes: 
--   Nome - Turma - NUSP
-- Gabriel Lemos Simão de Albuquerque T03 16906782  
-- Iury Burigo Miranda Rodrigues de Oliveira T02 14580689  
-- Caio Augusto de Carvalho T03 15635587  
-- Lucas de Sousa e Sousa T03 14543367  
-- Arthur da Silva Pereira T02 14559361  
-- Felipe Weffort de Macedo T02 17066652  
-------------------------------------------------------------------------

entity detectorborda is
    port(
        reset : in  bit; -- entrada de reset assincrono
        dado  : in  bit; -- entrada de dado: sinal cuja borda deve ser detectada
        clk   : in  bit; -- entrada de clock
        pulso : out bit  -- saida: pulso de um ciclo de clock apos dado subir
    );
end entity detectorborda;


architecture estrutural of detectorborda is

    component registrador_n is
        generic(
            dataSize : natural := 8
        );
        port(
            clk    : in  bit;
            reset  : in  bit;
            enable : in  bit;
            d      : in  bit_vector(dataSize-1 downto 0);
            q      : out bit_vector(dataSize-1 downto 0)
        );
    end component;

    signal d_ff1 : bit_vector(0 downto 0);
    signal d_ff2 : bit_vector(0 downto 0);
    signal out1  : bit_vector(0 downto 0);
    signal out2  : bit_vector(0 downto 0);
    signal enable_ff : bit;

begin

    -- Os dois flip-flops ficam sempre habilitados
    enable_ff <= '1';

    -- Entrada de FF1 recebe o sinal cujo acionamento deve ser detectado
    d_ff1(0) <= dado;

    -- Entrada de FF2 recebe a saida atrasada de FF1
    d_ff2(0) <= out1(0);

    -- Primeiro registrador de 1 bit: FF1
    FF1 : registrador_n
        generic map(
            dataSize => 1
        )
        port map(
            clk    => clk,
            reset  => reset,
            enable => enable_ff,
            d      => d_ff1,
            q      => out1
        );

    -- Segundo registrador de 1 bit: FF2
    FF2 : registrador_n
        generic map(
            dataSize => 1
        )
        port map(
            clk    => clk,
            reset  => reset,
            enable => enable_ff,
            d      => d_ff2,
            q      => out2
        );

    -- Pulso fica em 1 apenas quando out1 = 1 e out2 = 0
    pulso <= out1(0) and (not out2(0));

end architecture estrutural;
-------------------------------------------------------------------------
-- Arquivo   : ram_quiz.vhd
-- Projeto   : Show do Bitão (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Memória de Respostas e Flags de Uso de Perguntas
-------------------------------------------------------------------------
-- Revisoes  :
--     Data        Versao  Autor                    Descricao
--     2026-05-23  1.0     Leonardo N. Varella      versão inicial
--     2026-05-25  2.0     Antonio V. da S. Neto    Adaptação para bit
--                                                  e bit_vector, inclusão
--                                                  de comentários extras e
--                                                  aprimoramento do código
-------------------------------------------------------------------------


library ieee;
use ieee.numeric_bit.all;

entity ram_quiz is
    port (
        clk    : in  bit;                         -- Entrada de clock
        write_used : in  bit;                     -- Sinal de escrita: se '1', escreve '1' no campo de uso na próxima borda de clk
        reset_used : in  bit;                     -- Sinal de reset de uso: se '1', escreve '0' assincronamente no campo de uso
        address   : in  bit_vector(5 downto 0);   -- Endereço: 6 bits (64 perguntas)
        data_resp   : out bit_vector(3 downto 0); -- Saída: resposta da pergunta usada.
        data_used: out bit                        -- Saída: indicação de uso da pergunta no jogo ('0' livre, '1' usada)
    );
end entity ram_quiz;

architecture behavioral of ram_quiz is

    -- Estrutura interna da memória: MSB (4 bits) com gabarito; LSB (1 bit) com flag de uso
    type msb_mem_t is array (0 to 63) of bit_vector(3 downto 0);
    type lsb_mem_t is array (0 to 63) of bit;

    -- Iniciação: MSB com valores somente leitura fornecidos
    constant msb_mem : msb_mem_t := (
        0  => "1000",
        1  => "0100",
        2  => "0010",
        3  => "0001",
        4  => "0001",
        5  => "0010",
        6  => "0100",
        7  => "1000",
        8  => "1000",
        9  => "0100",
        10 => "0010",
        11 => "0001",
        12 => "0001",
        13 => "0010",
        14 => "0100",
        15 => "1000",
        16 => "1000",
        17 => "0001",
        18 => "1000",
        19 => "0001",
        20 => "0100",
        21 => "0010",
        22 => "0100",
        23 => "0010",
        24 => "1000",
        25 => "0001",
        26 => "1000",
        27 => "0001",
        28 => "0100",
        29 => "0010",
        30 => "0100",
        31 => "0010",
        32 => "0001",
        33 => "0010",
        34 => "0100",
        35 => "1000",
        36 => "1000",
        37 => "0100",
        38 => "0010",
        39 => "0001",
        40 => "0001",
        41 => "0010",
        42 => "0100",
        43 => "1000",
        44 => "1000",
        45 => "0100",
        46 => "0010",
        47 => "0001",
        48 => "0001",
        49 => "0001",
        50 => "0001",
        51 => "0001",
        52 => "0010",
        53 => "0010",
        54 => "0010",
        55 => "0010",
        56 => "0100",
        57 => "0100",
        58 => "0100",
        59 => "0100",
        60 => "1000",
        61 => "1000",
        62 => "1000",
        63 => "1000"
    );

    -- LSB: Começa com '0' e é modificada durante o funcionamento
    signal lsb_mem : lsb_mem_t := (others => '0');

begin

    -- Leitura assíncrona da memória
    data_resp <= msb_mem(to_integer(unsigned(address)));
    data_used <= lsb_mem(to_integer(unsigned(address)));

    -- Processamento síncrono do LSB (flag de uso)
    --   reset_used: Se '1', assincronamente coloca LSB em '0'
    --   write_used Se '1', coloca LSB em '1' na próxima borda do clock
    lsb_logic : process(clk, reset_used)
    begin
        if reset_used = '1' then
            lsb_mem <= (others => '0');
        elsif rising_edge(clk) then
            if write_used = '1' then
                lsb_mem(to_integer(unsigned(address))) <= '1';
			else  -- Não faz nada se não tiver escrita ativada
			    NULL;
			end if;	
        end if;
    end process lsb_logic;

end architecture behavioral;-------------------------------------------------------------------------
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

-------------------------------------------------------------------------
-- Wrapper para simulacao no Digital via External File / GHDL
-- Entidade exigida pelo Digital: UserCode
-- Todas as portas externas foram transformadas em std_logic escalares
-- para evitar problemas com vetores e palavras reservadas in/out.
-------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity show_bitao_digital_usercode is
    port(
        clock              : in  std_logic;
        reset              : in  std_logic;
        dificuldade        : in  std_logic;
        inicio_confirmacao : in  std_logic;
        alternativa3       : in  std_logic;
        alternativa2       : in  std_logic;
        alternativa1       : in  std_logic;
        alternativa0       : in  std_logic;

        fim : out std_logic;

        pts_hex1_6 : out std_logic;
        pts_hex1_5 : out std_logic;
        pts_hex1_4 : out std_logic;
        pts_hex1_3 : out std_logic;
        pts_hex1_2 : out std_logic;
        pts_hex1_1 : out std_logic;
        pts_hex1_0 : out std_logic;

        pts_hex0_6 : out std_logic;
        pts_hex0_5 : out std_logic;
        pts_hex0_4 : out std_logic;
        pts_hex0_3 : out std_logic;
        pts_hex0_2 : out std_logic;
        pts_hex0_1 : out std_logic;
        pts_hex0_0 : out std_logic;

        db_altEscolhida3 : out std_logic;
        db_altEscolhida2 : out std_logic;
        db_altEscolhida1 : out std_logic;
        db_altEscolhida0 : out std_logic;

        db_resposta3 : out std_logic;
        db_resposta2 : out std_logic;
        db_resposta1 : out std_logic;
        db_resposta0 : out std_logic;

        db_numRodada3 : out std_logic;
        db_numRodada2 : out std_logic;
        db_numRodada1 : out std_logic;
        db_numRodada0 : out std_logic;

        db_ultRodada3 : out std_logic;
        db_ultRodada2 : out std_logic;
        db_ultRodada1 : out std_logic;
        db_ultRodada0 : out std_logic;

        db_pts_totais7 : out std_logic;
        db_pts_totais6 : out std_logic;
        db_pts_totais5 : out std_logic;
        db_pts_totais4 : out std_logic;
        db_pts_totais3 : out std_logic;
        db_pts_totais2 : out std_logic;
        db_pts_totais1 : out std_logic;
        db_pts_totais0 : out std_logic;

        db_estado3 : out std_logic;
        db_estado2 : out std_logic;
        db_estado1 : out std_logic;
        db_estado0 : out std_logic
    );
end entity show_bitao_digital_usercode;

architecture adaptador of show_bitao_digital_usercode is

    function sl_to_bit(s : std_logic) return bit is
    begin
        if s = '1' then
            return '1';
        else
            return '0';
        end if;
    end function;

    function bit_to_sl(b : bit) return std_logic is
    begin
        if b = '1' then
            return '1';
        else
            return '0';
        end if;
    end function;

    signal b_clock              : bit;
    signal b_reset              : bit;
    signal b_dificuldade        : bit;
    signal b_inicio_confirmacao : bit;
    signal b_alternativa        : bit_vector(3 downto 0);

    signal b_fim : bit;
    signal b_pts_hex1 : bit_vector(6 downto 0);
    signal b_pts_hex0 : bit_vector(6 downto 0);
    signal b_db_altEscolhida : bit_vector(3 downto 0);
    signal b_db_resposta     : bit_vector(3 downto 0);
    signal b_db_numRodada    : bit_vector(3 downto 0);
    signal b_db_ultRodada    : bit_vector(3 downto 0);
    signal b_db_pts_totais   : bit_vector(7 downto 0);
    signal b_db_estado       : bit_vector(3 downto 0);

begin

    b_clock              <= sl_to_bit(clock);
    b_reset              <= sl_to_bit(reset);
    b_dificuldade        <= sl_to_bit(dificuldade);
    b_inicio_confirmacao <= sl_to_bit(inicio_confirmacao);

    b_alternativa(3) <= sl_to_bit(alternativa3);
    b_alternativa(2) <= sl_to_bit(alternativa2);
    b_alternativa(1) <= sl_to_bit(alternativa1);
    b_alternativa(0) <= sl_to_bit(alternativa0);

    DUT : entity work.show_bitao
        port map(
            clock              => b_clock,
            reset              => b_reset,
            dificuldade        => b_dificuldade,
            inicio_confirmacao => b_inicio_confirmacao,
            alternativa        => b_alternativa,

            fim      => b_fim,
            pts_hex1 => b_pts_hex1,
            pts_hex0 => b_pts_hex0,

            db_altEscolhida => b_db_altEscolhida,
            db_resposta     => b_db_resposta,
            db_numRodada    => b_db_numRodada,
            db_ultRodada    => b_db_ultRodada,
            db_pts_totais   => b_db_pts_totais,
            db_estado       => b_db_estado
        );

    fim <= bit_to_sl(b_fim);

    pts_hex1_6 <= bit_to_sl(b_pts_hex1(6));
    pts_hex1_5 <= bit_to_sl(b_pts_hex1(5));
    pts_hex1_4 <= bit_to_sl(b_pts_hex1(4));
    pts_hex1_3 <= bit_to_sl(b_pts_hex1(3));
    pts_hex1_2 <= bit_to_sl(b_pts_hex1(2));
    pts_hex1_1 <= bit_to_sl(b_pts_hex1(1));
    pts_hex1_0 <= bit_to_sl(b_pts_hex1(0));

    pts_hex0_6 <= bit_to_sl(b_pts_hex0(6));
    pts_hex0_5 <= bit_to_sl(b_pts_hex0(5));
    pts_hex0_4 <= bit_to_sl(b_pts_hex0(4));
    pts_hex0_3 <= bit_to_sl(b_pts_hex0(3));
    pts_hex0_2 <= bit_to_sl(b_pts_hex0(2));
    pts_hex0_1 <= bit_to_sl(b_pts_hex0(1));
    pts_hex0_0 <= bit_to_sl(b_pts_hex0(0));

    db_altEscolhida3 <= bit_to_sl(b_db_altEscolhida(3));
    db_altEscolhida2 <= bit_to_sl(b_db_altEscolhida(2));
    db_altEscolhida1 <= bit_to_sl(b_db_altEscolhida(1));
    db_altEscolhida0 <= bit_to_sl(b_db_altEscolhida(0));

    db_resposta3 <= bit_to_sl(b_db_resposta(3));
    db_resposta2 <= bit_to_sl(b_db_resposta(2));
    db_resposta1 <= bit_to_sl(b_db_resposta(1));
    db_resposta0 <= bit_to_sl(b_db_resposta(0));

    db_numRodada3 <= bit_to_sl(b_db_numRodada(3));
    db_numRodada2 <= bit_to_sl(b_db_numRodada(2));
    db_numRodada1 <= bit_to_sl(b_db_numRodada(1));
    db_numRodada0 <= bit_to_sl(b_db_numRodada(0));

    db_ultRodada3 <= bit_to_sl(b_db_ultRodada(3));
    db_ultRodada2 <= bit_to_sl(b_db_ultRodada(2));
    db_ultRodada1 <= bit_to_sl(b_db_ultRodada(1));
    db_ultRodada0 <= bit_to_sl(b_db_ultRodada(0));

    db_pts_totais7 <= bit_to_sl(b_db_pts_totais(7));
    db_pts_totais6 <= bit_to_sl(b_db_pts_totais(6));
    db_pts_totais5 <= bit_to_sl(b_db_pts_totais(5));
    db_pts_totais4 <= bit_to_sl(b_db_pts_totais(4));
    db_pts_totais3 <= bit_to_sl(b_db_pts_totais(3));
    db_pts_totais2 <= bit_to_sl(b_db_pts_totais(2));
    db_pts_totais1 <= bit_to_sl(b_db_pts_totais(1));
    db_pts_totais0 <= bit_to_sl(b_db_pts_totais(0));

    db_estado3 <= bit_to_sl(b_db_estado(3));
    db_estado2 <= bit_to_sl(b_db_estado(2));
    db_estado1 <= bit_to_sl(b_db_estado(1));
    db_estado0 <= bit_to_sl(b_db_estado(0));

end architecture adaptador;
