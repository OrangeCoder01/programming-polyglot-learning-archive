library ieee;
use ieee.std_logic_1164.all;

entity en_sop_func is
    port 
    (
        a, b, c, d : in  std_logic;
        f          : out std_logic
    );
end entity en_sop_func;

architecture ar_sop_func of en_sop_func is
    signal abcd : std_logic_vector(3 downto 0);
begin
    abcd <= a & b & c & d;

    with abcd select
        f <= '1' when "0000" | "0010" | "0101" | "0111" | "1000" | "1010" | "1101" | "1111",
             '0' when others;
end architecture ar_sop_func;