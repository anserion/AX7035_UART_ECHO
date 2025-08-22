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

--8N1 RS232 UART receiver
library IEEE;
use IEEE.STD_LOGIC_1164.ALL, IEEE.STD_LOGIC_ARITH.ALL, ieee.std_logic_unsigned.all;

entity byte_receiver is
  Generic (TICKS_PER_BIT: natural range 0 to 255);
  Port (CLK,EN,RX: in STD_LOGIC;
        DOUT: out STD_LOGIC_VECTOR (7 downto 0);
        RDY: out STD_LOGIC);
end byte_receiver;

architecture Behavioral of byte_receiver is
constant TICKS4: natural range 0 to 63:=TICKS_PER_BIT/4;
signal ready_reg, idle_reg: std_logic;
signal dout_reg:std_logic_vector(7 downto 0);
begin
  RDY<=ready_reg; DOUT<=dout_reg;
  process(CLK)
    variable fsm: natural range 0 to 7:=0;
    variable cnt: natural range 0 to 255:=0;
    variable bits_cnt: natural range 0 to 7:=0;
  begin
    if rising_edge(CLK) and EN='1' then
       case fsm is
       when 0 => fsm:=1; ready_reg<='1'; dout_reg<=(others=>'0'); -- init
       when 1 => if RX='0' --catch start bit
                 then fsm:=2; cnt:=0; ready_reg<='0'; idle_reg<='0';
                 end if; 
       when 2 => if cnt=TICKS_PER_BIT+TICKS4 --latency cycle
                 then fsm:=3; bits_cnt:=0;
                 else cnt:=cnt+1;
                 end if; 
       when 3 => fsm:=4; cnt:=0; dout_reg(bits_cnt)<=RX; --catch bit with 1/4 shift after start
       when 4 => if cnt=TICKS_PER_BIT then fsm:=5; else cnt:=cnt+1; end if; --latency cycle
       when 5 => if bits_cnt=7 then fsm:=6; cnt:=0; else fsm:=3; bits_cnt:=bits_cnt+1; end if;
       when 6 => if cnt=TICKS_PER_BIT then fsm:=7; else cnt:=cnt+1; end if; --latency cycle
       when 7 => if RX='1' then fsm:=1; ready_reg<='1'; end if; --catch stop bit
       when others => null;
       end case;
    end if;
  end process;
end Behavioral;
