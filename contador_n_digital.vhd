-------------------------------------------------------------------------
-- Arquivo   : contador_n_digital.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Versao compativel com Digital/GHDL
--             Contador crescente parametrizavel por modulo
--             Conta de 0 ate module-1 e depois retorna para 0
--             Reset assincrono ativo em '1'
--             Enable ativo em '1'
--             Saida fim = '1' quando q = module-1
-------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity contador_n is
    generic(
        module : natural := 4
    );
    port(
        reset  : in  std_logic;
        clk    : in  std_logic;
        enable : in  std_logic;
        fim    : out std_logic;
        q      : out std_logic_vector(natural(ceil(log2(real(module))))-1 downto 0)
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

    q <= std_logic_vector(contagem);

    fim <= '1' when contagem = limite else '0';

end architecture comportamental;
