library ieee;
use ieee.std_logic_1164.all;

entity en_prio_encoder_16to4 is
    port
    (
        d : in  std_logic_vector(15 downto 0);
        y : out std_logic_vector(3 downto 0)
    );
end entity en_prio_encoder_16to4;

architecture ar_prio_encoder_16to4 of en_prio_encoder_16to4 is
begin
    y <= "1111" when d(15) = '1' else
         "1110" when d(14) = '1' else
         "1101" when d(13) = '1' else
         "1100" when d(12) = '1' else
         "1011" when d(11) = '1' else
         "1010" when d(10) = '1' else
         "1001" when d(9)  = '1' else
         "1000" when d(8)  = '1' else
         "0111" when d(7)  = '1' else
         "0110" when d(6)  = '1' else
         "0101" when d(5)  = '1' else
         "0100" when d(4)  = '1' else
         "0011" when d(3)  = '1' else
         "0010" when d(2)  = '1' else
         "0001" when d(1)  = '1' else
         "0000";
end architecture ar_prio_encoder_16to4;