library ieee;
use ieee.std_logic_1164.all;

entity d_ff_sync is
    port
    (
        rst, d, clk: in std_logic;
        q: out std_logic
    );
end entity d_ff_sync;

architecture rtl of d_ff_sync is
    begin
        p1: process (clk)
            begin
                if(rising_edge(clk)) then
                    if(rst = '1') then
                        q <= '0';
                    else
                        q <= d;
                    end if;
                end if;
        end process p1;
end architecture rtl;