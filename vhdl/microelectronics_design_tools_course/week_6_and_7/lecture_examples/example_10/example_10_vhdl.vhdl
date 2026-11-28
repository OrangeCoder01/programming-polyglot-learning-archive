library ieee;
use ieee.std_logic_1164.all;

entity piso is
    generic(N : positive := 16);
    port
    (
        clk, rst, load: in std_logic;
        s_in: in std_logic_vector(N-1 downto 0);
        s_out: out std_logic
    );
end entity piso;

architecture rtl of piso is
    signal sig: std_logic_vector(N-1 downto 0);
    begin
        p1: process(clk, rst)
            begin
                if(rst = '1') then
                    sig <= (others => '0');
                elsif(rising_edge(clk)) then
                    if (load = '1') then
                        sig <= s_in;
                    else
                        sig <= '0' & sig(N-1 downto 1);
                    end if;
                end if;
        end process p1;
        s_out <= sig(0);
end architecture rtl;