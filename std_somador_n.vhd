-------------------------------------------------------------------------
-- Arquivo   : somador_n.vhd
-- Projeto   : Show do Bitão (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Versao compativel com Digital/GHDL
--             Somador binario parametrizavel de n bits
--             Soma A + B + Cin
--             Nao possui saida de carry out
-------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity std_somador_n is
    generic(
        dataSize : natural := 8
    );
    port(
        a   : in  std_logic_vector(dataSize-1 downto 0);
        b   : in  std_logic_vector(dataSize-1 downto 0);
        cin : in  std_logic;
        sum : out std_logic_vector(dataSize-1 downto 0)
    );
end entity std_somador_n;


architecture estrutural of std_somador_n is

    signal carry : std_logic_vector(dataSize downto 0);

begin

    carry(0) <= cin;

    gen_somador : for i in 0 to dataSize-1 generate
    begin

        sum(i) <= a(i) xor b(i) xor carry(i);

        carry(i+1) <= (a(i) and b(i)) or
                      (a(i) and carry(i)) or
                      (b(i) and carry(i));

    end generate gen_somador;

end architecture estrutural;