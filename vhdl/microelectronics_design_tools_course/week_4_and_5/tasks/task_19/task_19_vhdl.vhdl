library ieee;
use ieee.std_logic_1164.all;

entity en_mux8to1_4bit is
    port 
    (
        d0, d1, d2, d3 : in  std_logic_vector(3 downto 0);
        d4, d5, d6, d7 : in  std_logic_vector(3 downto 0);
        sel            : in  std_logic_vector(2 downto 0);
        y              : out std_logic_vector(3 downto 0)
    );
end entity en_mux8to1_4bit;

architecture ar_mux8to1_4bit of en_mux8to1_4bit is
begin
    with sel select
        y <= d0 when "000",
             d1 when "001",
             d2 when "010",
             d3 when "011",
             d4 when "100",
             d5 when "101",
             d6 when "110",
             d7 when "111",
             (others => '0') when others;
end architecture ar_mux8to1_4bit;