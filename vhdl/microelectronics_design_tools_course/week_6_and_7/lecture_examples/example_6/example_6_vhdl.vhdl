library ieee;
use ieee.std_logic_1164.all;

entity pipo_async_neg_reset is -- PIPO (Parallel Input Parallel Output) Asynchronous Negative Reset (with falling edge)
    port
    (
        rstn, clk: in std_logic;
        d: in std_logic_vector(3 downto 0);
        q: out std_logic_vector(3 downto 0)
    );
end entity pipo_async_neg_reset;


architecture rtl of pipo_async_neg_reset is
    begin
        p1: process(rstn, clk)
                if (rstn = '0') then
                    q <= (others => '0');
                elsif(falling_edge(clk)) then
                    q <= d;
                end if;
        end process p1;
end architecture rtl;