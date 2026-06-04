-------------------------------------------------------------------------
-- Arquivo   : mux_n.vhd
-- Projeto   : Show do Bitao (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Multiplexador 2x1 parametrizavel de n bits
--             Quando sel = '0', s recebe e0
--             Quando sel = '1', s recebe e1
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
-------------------------------------------------------------------------

entity mux_n is
    generic(
        dataSize : natural := 8
    );
    port(
        e0  : in  bit_vector(dataSize-1 downto 0); -- entrada de dados 0
        e1  : in  bit_vector(dataSize-1 downto 0); -- entrada de dados 1
        sel : in  bit;                             -- sinal de selecao
        s   : out bit_vector(dataSize-1 downto 0)  -- saida de dados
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
