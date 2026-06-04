-------------------------------------------------------------------------
-- Arquivo   : detectorborda_digital.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Versao compativel com Digital/GHDL ou simuladores que usam
--             std_logic. Use apenas para simulacao no Digital/Multisim.
--             Para a entrega, use detectorborda.vhd.
-------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity detectorborda is
    port(
        reset : in  std_logic;
        dado  : in  std_logic;
        clk   : in  std_logic;
        pulso : out std_logic
    );
end entity detectorborda;

architecture simulacao of detectorborda is

    signal out1 : std_logic := '0';
    signal out2 : std_logic := '0';

begin

    process(clk, reset)
    begin
        if reset = '1' then
            out1 <= '0';
            out2 <= '0';
        elsif rising_edge(clk) then
            out1 <= dado;
            out2 <= out1;
        end if;
    end process;

    pulso <= out1 and (not out2);

end architecture simulacao;
