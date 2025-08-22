--Copyright 2025 Andrey S. Ionisyan (anserion@gmail.com)
--Licensed under the Apache License, Version 2.0 (the "License");
--you may not use this file except in compliance with the License.
--You may obtain a copy of the License at
--    http://www.apache.org/licenses/LICENSE-2.0
--Unless required by applicable law or agreed to in writing, software
--distributed under the License is distributed on an "AS IS" BASIS,
--WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
--See the License for the specific language governing permissions and
--limitations under the License.
------------------------------------------------------------------

--8N1 RS232 UART transmitter
library IEEE; 
use IEEE.STD_LOGIC_1164.ALL, IEEE.STD_LOGIC_ARITH.ALL, ieee.std_logic_unsigned.all;

entity byte_transmitter is
  Port (CLK,STB: in STD_LOGIC;
        DIN: in STD_LOGIC_VECTOR (7 downto 0);
        TX,RDY: out STD_LOGIC);
end byte_transmitter;

architecture Behavioral of byte_transmitter is
signal ready_reg,tx_reg: std_logic;
begin
  TX<=tx_reg; RDY<=ready_reg;
  process(CLK)
    variable fsm: natural range 0 to 3:=0;
    variable bits_cnt: natural range 0 to 7:=0;
  begin
    if rising_edge(CLK) then
       case fsm is
       when 0 => fsm:=1; ready_reg<='1'; tx_reg<='1'; -- init
       when 1 => if STB='1'
                 then fsm:=2; ready_reg<='0'; tx_reg<='0'; bits_cnt:=0; --start bit
                 end if;
       when 2 => tx_reg<=DIN(bits_cnt); --send current bit
                 if bits_cnt=7 then fsm:=3; else bits_cnt:=bits_cnt+1; end if;
       when 3 => fsm:=1; ready_reg<='1'; tx_reg<='1'; --stop bit
       when others => null;
       end case;
    end if;
  end process;
end Behavioral;
