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

end architecture comportamental;