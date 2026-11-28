library ieee;
use ieee.std_logic_1164.all;

entity d_ff_async_enabled_neg_rest is -- D Flip Flop Aysnchronous Enabled negative Rest (active low)
    port
    (
        en, rtsn, clk, d: in std_logic;
        q: out std_logic
    );
end entity d_ff_async_enabled_neg_rest;

architecture rtl of d_ff_async_enabled_neg_rest is
    begin
        p1: process(rstn, clk)
            begin
                if(rtsn = '0') then
                    q <= '0';
                elsif(rising_edge(clk)) then
                    if(en = '1') then
                        q <= d;
                    end if;
                end if;
        end process p1;
end architecture rtl;