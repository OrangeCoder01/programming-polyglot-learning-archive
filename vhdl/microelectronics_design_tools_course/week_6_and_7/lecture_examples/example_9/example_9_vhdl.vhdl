library ieee;
use ieee.std_logic_1164.all;

entity sipo is
    generic(N : positive := 16);
    port
    (
        clk, rst: in std_logic;
        s_in: in std_logic;
        s_out: out std_logic_vector(N-1 downto 0)
    );
end entity sipo;

architecture rtl of sipo is
    signal sig: std_logic_vector(N-1 downto 0);
    begin
        p1: process(clk, rst)
            begin
                if(rst = '1') then
                    sig <= (others => '0');
                elsif(rising_edge(clk)) then
                    sig <= s_in & sig(N-1 downto 1); -- LSB first then MSB last
                end if;
        end process p1;
    s_out <= sig;
end architecture rtl;