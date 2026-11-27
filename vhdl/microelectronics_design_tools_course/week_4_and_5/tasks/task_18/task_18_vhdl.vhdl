library ieee;
use ieee.std_logic_1164.all;

entity en_gray_to_bin3 is
    port 
    (
        gray : in  std_logic_vector(2 downto 0);
        bin  : out std_logic_vector(2 downto 0)
    );
end entity en_gray_to_bin3;

architecture ar_gray_to_bin3 of en_gray_to_bin3 is
begin
    with gray select
        bin <= "000" when "000",
               "001" when "001",
               "010" when "011",
               "011" when "010",
               "100" when "110",
               "101" when "111",
               "110" when "101",
               "111" when "100",
               "000" when others;
end architecture ar_gray_to_bin3;