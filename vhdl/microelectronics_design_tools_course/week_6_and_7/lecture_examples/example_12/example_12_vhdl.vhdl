library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity down_count is
    port
    (
        clk, rstn, e:in std_logic;
        q: out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of down_count is
    signal count:unsigned(3 downto 0);
    begin
        process(clk,rstn) 
            begin
                if rstn='0' then 
                    count<=(others=>'0');
                elsif rising_edge(clk) then
                    if e='1' then 
                        count<=count-1;
                    end if;
                end if;
        end process;
q <=std_logic_vector(count); 
end rtl;