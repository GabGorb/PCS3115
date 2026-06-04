-------------------------------------------------------------------------
-- Arquivo   : somador_n.vhd
-- Projeto   : Show do Bitão (PCS3115 - Sistemas Digitais I)
-------------------------------------------------------------------------
-- Descricao : Somador binario parametrizavel de n bits
--             Realiza sum = a + b + cin
--             Nao possui saida de carry out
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

entity somador_n is
    generic(
        dataSize : natural := 8
    );
    port(
        a   : in  bit_vector(dataSize-1 downto 0); -- entrada de dados A
        b   : in  bit_vector(dataSize-1 downto 0); -- entrada de dados B
        cin : in  bit;                             -- carry in
        sum : out bit_vector(dataSize-1 downto 0)  -- soma A + B + Cin
    );
end entity somador_n;


architecture fluxo_dados of somador_n is

    -- Vetor interno de carries.
    -- carry(0) recebe cin.
    -- carry(dataSize) seria o carry out final, mas nao e usado como saida.
    signal carry : bit_vector(dataSize downto 0);

begin

    carry(0) <= cin;

    -- Somador ripple-carry formado por dataSize somadores completos de 1 bit
    gen_somador : for i in 0 to dataSize-1 generate
    begin

        -- Soma de 1 bit:
        -- sum(i) = a(i) xor b(i) xor carry(i)
        sum(i) <= a(i) xor b(i) xor carry(i);

        -- Carry para o proximo bit:
        -- carry(i+1) = ab + a.carry + b.carry
        carry(i+1) <= (a(i) and b(i)) or
                      (a(i) and carry(i)) or
                      (b(i) and carry(i));

    end generate gen_somador;

end architecture fluxo_dados;