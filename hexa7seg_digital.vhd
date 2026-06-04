-------------------------------------------------------------------------
-- Arquivo   : hexa7seg_digital.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Versao compativel com Digital/GHDL
--             Decodificador de nibble hexadecimal para display de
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

library ieee;
use ieee.std_logic_1164.all;

entity hexa7seg is
    port(
        hexa : in  std_logic_vector(3 downto 0);
        sseg : out std_logic_vector(6 downto 0)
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
