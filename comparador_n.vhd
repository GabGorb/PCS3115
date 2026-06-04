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

end architecture fluxo_dados;