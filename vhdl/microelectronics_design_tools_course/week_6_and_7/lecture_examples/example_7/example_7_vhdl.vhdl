library ieee;
use ieee.std_logic_1164.all;

entity pipo_async_pos_reset is -- PIPO Asyncronous Positive Reset
    generic(N : positive := 16);
    port
    (
        rst, clk: in std_logic;
        d: in std_logic_vector( N-1 downto 0);
        q: out std_logic_vector(N-1 downto 0)
    );
end entity pipo_async_pos_reset;

architecture rtl of pipo_async_pos_reset is
    begin
        p1: process(clk, rst)
            begin
                if(rst = '1') then
                    q <= (others => '0');
                elsif(rising_edge(clk)) then
                    q <= d;
                end if;
        end process p1;
end architecture rtl;