-------------------------------------------------------------------------
-- Arquivo   : mux_n_digital.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Versao compativel com Digital/GHDL
--             Multiplexador 2x1 parametrizavel de n bits
--             Quando sel = '0', s recebe e0
--             Quando sel = '1', s recebe e1
-------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity mux_n is
    generic(
        dataSize : natural := 8
    );
    port(
        e0  : in  std_logic_vector(dataSize-1 downto 0);
        e1  : in  std_logic_vector(dataSize-1 downto 0);
        sel : in  std_logic;
        s   : out std_logic_vector(dataSize-1 downto 0)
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
