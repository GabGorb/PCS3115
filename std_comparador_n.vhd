-------------------------------------------------------------------------
-- Arquivo   : comparador_n_digital.vhd
-- Projeto   : Show do Bitão (PCS3115 - Sistemas Digitais I)
-- Descricao : Versao do comparador_n adaptada para simular no Digital
-------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity comparador_n is
    port(
        a      : in  std_logic_vector(7 downto 0);
        b      : in  std_logic_vector(7 downto 0);
        a_gt_b : out std_logic;
        a_eq_b : out std_logic;
        a_lt_b : out std_logic
    );
end entity comparador_n;

architecture fluxo_dados of comparador_n is
begin

    a_gt_b <= '1' when unsigned(a) > unsigned(b) else '0';
    a_eq_b <= '1' when unsigned(a) = unsigned(b) else '0';
    a_lt_b <= '1' when unsigned(a) < unsigned(b) else '0';

end architecture fluxo_dados;