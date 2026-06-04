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
