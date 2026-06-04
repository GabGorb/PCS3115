-------------------------------------------------------------------------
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
