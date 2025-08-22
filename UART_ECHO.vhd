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

library IEEE;
use IEEE.STD_LOGIC_1164.ALL, IEEE.STD_LOGIC_ARITH.ALL, ieee.std_logic_unsigned.all;

entity UART_ECHO is
    Port (SYS_CLK,UART_RX,RESET: in STD_LOGIC; UART_TX: out STD_LOGIC;
          SMG_DATA: out STD_LOGIC_VECTOR (7 downto 0);
          SCAN_SIG: out STD_LOGIC_VECTOR (5 downto 0));
end UART_ECHO;

architecture Behavioral of UART_ECHO is
component CLK_GEN
  Generic (TICKS_PER_SIGNAL: natural);
  Port (CLK_IN,EN,RESET: in STD_LOGIC; CLK_OUT : out  STD_LOGIC);
end component;
component SMG_x16_driver is
    Port (clk,en: in std_logic; NUM_16x: in STD_LOGIC_VECTOR(23 downto 0); 
          mask_dp, mask_dig: in STD_LOGIC_VECTOR(5 downto 0);
          SEG: out STD_LOGIC_VECTOR(7 downto 0); DIG: out STD_LOGIC_VECTOR(5 downto 0));
end component;
component FIFO is
  Generic (FIFO_SIZE: natural range 1 to 1023; DSIZE: natural range 1 to 64);
  Port (CLK, GET_CMD, PUT_CMD: in STD_LOGIC;
        DIN: in std_logic_vector(DSIZE-1 downto 0);
        DOUT: out std_logic_vector(DSIZE-1 downto 0);
        EMPTY,FULL: out std_logic);
end component;
component byte_transmitter
  Port (CLK,STB: in STD_LOGIC; DIN: in STD_LOGIC_VECTOR (7 downto 0); TX,RDY: out STD_LOGIC);
end component;
component byte_receiver is
  Generic (TICKS_PER_BIT: natural range 0 to 255);
  Port (CLK,EN,RX: in STD_LOGIC; DOUT: out STD_LOGIC_VECTOR (7 downto 0); RDY: out STD_LOGIC);
end component;

signal CLK, CLK_SMG, CLK_UART: std_logic;
signal send_ok, receive_ok, fifo_empty, fifo_full: std_logic:='0';
signal byte_in,byte_out,fifo_in,fifo_out: std_logic_vector(7 downto 0);
signal send_strob, receive_en, fifo_get,fifo_put:std_logic:='0';
signal IRQ_ENTER, IRQ_ENTER_OK: std_logic:='0';
signal IRQ_out,byte_out_orig: std_logic_vector(7 downto 0);
signal byte_op1,byte_op2,byte_op3: std_logic_vector(7 downto 0);

begin
  CLK_GEN_1MHz_chip: CLK_GEN generic map(50) port map(SYS_CLK,'1','0',CLK);
  CLK_GEN_10kHz_UART: CLK_GEN generic map(5000) port map(SYS_CLK,'1','0',CLK_UART);
  CLK_GEN_10kHz_SMG: CLK_GEN generic map(5000) port map(SYS_CLK,'1','0',CLK_SMG);
  UART_TRANSMITTER: byte_transmitter port map(CLK_UART,send_strob,byte_out,UART_TX,send_ok);
  UART_RECEIVER: byte_receiver generic map(100) port map(CLK,receive_en,UART_RX,byte_in,receive_ok);
  FIFO_chip: FIFO generic map(256,8) port map(CLK,fifo_get,fifo_put,fifo_in,fifo_out,fifo_empty,fifo_full);
  SMG_x16_driver_chip: SMG_x16_driver port map(CLK_SMG, '1',
                                               byte_op3 & byte_op1 & byte_out,
                                               "101011", "000000",SMG_DATA, SCAN_SIG);
              
  send_proc: process(CLK)
  variable fsm:natural range 0 to 7:=0;
  begin
    if rising_edge(CLK) then
       case fsm is
       when 0=>fsm:=1; send_strob<='0'; fifo_get<='0'; IRQ_ENTER<='0';  --init
       when 1=>if send_ok='1' and fifo_empty='0' 
               then byte_op3<=byte_op2; byte_op2<=byte_op1; byte_op1<=byte_out;
                    fsm:=2; fifo_get<='1';
               end if;
       when 2=>fsm:=3; byte_out<=fifo_out; fifo_get<='0';
       --------------------------------------------------
       when 3=>byte_out_orig<=byte_out; --very usefull trick
               if byte_out=x"0D" then fsm:=4; IRQ_ENTER<='1'; else fsm:=5; end if; --reaction for ENTER in stream
       when 4=>IRQ_ENTER<='0'; if IRQ_ENTER_OK='1' then fsm:=5; byte_out<=IRQ_out; end if;
       --------------------------------------------------
       when 5=>fsm:=6; send_strob<='1'; --order to transmit
       when 6=>if send_ok='0' then fsm:=7; end if; --wait until transmit really begin
       when 7=>if send_ok='1' then send_strob<='0'; fsm:=1; end if; --transmit ok
       when others=>null;
       end case;
    end if;
  end process;

  receive_proc: process(CLK)
  variable fsm:natural range 0 to 7:=0;
  begin
    if rising_edge(CLK) then
       case fsm is
       when 0=>fsm:=1; receive_en<='1'; fifo_put<='0'; --init
       when 1=> if receive_ok='1' then fsm:=2; fifo_in<=byte_in; end if;
       when 2=> fsm:=3; if fifo_full='0' then fifo_put<='1'; else fifo_put<='0'; end if;
       when 3=> fifo_put<='0'; if receive_ok='1' then fsm:=4; else fsm:=1; end if;
       when 4=> if receive_ok='0' then fsm:=1; end if;
       when others=>null;
       end case;
    end if;
  end process;
  
  IRQ_ENTER_proc: process(CLK)
  variable tmp:std_logic_vector(15 downto 0);
  begin
    if rising_edge(CLK) then
      if IRQ_ENTER='0' then IRQ_out<=x"00"; IRQ_ENTER_OK<='0'; end if;
      if IRQ_ENTER='1' then
        if byte_op2=x"2B" then IRQ_out<=(byte_op3+byte_op1)-x"30"; end if;
        if byte_op2=x"2D" then IRQ_out<=(byte_op3-x"30")-(byte_op1-x"30")+x"30"; end if;
        if byte_op2=x"2A" then
           tmp:=(byte_op3-x"30")*(byte_op1-x"30");
           IRQ_out<=tmp(7 downto 0)+x"30"; 
        end if;
        IRQ_ENTER_OK<='1'; 
      end if;
    end if;
  end process;
end Behavioral;
