library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_UART_ECHO is
end tb_UART_ECHO;

architecture Behavioral of tb_UART_ECHO is
  component UART_ECHO
    Port (SYS_CLK,UART_RX,RESET: in STD_LOGIC; UART_TX: out STD_LOGIC;
          SMG_DATA: out STD_LOGIC_VECTOR (7 downto 0);
          SCAN_SIG: out STD_LOGIC_VECTOR (5 downto 0));
  end component;
   --Inputs
   signal SYS_CLK: std_logic := '0';
   signal UART_RX: std_logic := '1';
   signal RESET: std_logic := '1';
 	--Outputs
   signal UART_TX: std_logic;
   signal SMG_DATA: STD_LOGIC_VECTOR (7 downto 0);
   signal SCAN_SIG: STD_LOGIC_VECTOR (5 downto 0);
   -- Clock period definitions
   constant SYS_CLK_period : time := 20 ns;
   -- others
   signal clk_cnt: natural:=0;
begin
   uut: UART_ECHO PORT MAP (SYS_CLK,UART_RX,RESET,UART_TX,SMG_DATA,SCAN_SIG);
   -- Clock process definitions
   SYS_CLK_process :process
   begin
     SYS_CLK <= '0'; wait for SYS_CLK_period/2;
     SYS_CLK <= '1'; wait for SYS_CLK_period/2;
     clk_cnt <= clk_cnt+1;
   end process;
   -- Stimulus process
   stim_proc: process
   begin		
      wait for SYS_CLK_period;
      if clk_cnt= 10 then UART_RX<='1'; RESET<='1'; end if;
      if clk_cnt= 1000 then RESET<='0'; end if;
      if clk_cnt= 20000 then RESET<='1'; end if;
      -- receive "3"=31h
      if clk_cnt= 100000 then UART_RX<='0'; end if; --start bit
      if clk_cnt= 110000 then UART_RX<='1'; end if; --0
      if clk_cnt= 120000 then UART_RX<='0'; end if; --1
      if clk_cnt= 130000 then UART_RX<='0'; end if; --2
      if clk_cnt= 140000 then UART_RX<='0'; end if; --3
      if clk_cnt= 150000 then UART_RX<='1'; end if; --4
      if clk_cnt= 160000 then UART_RX<='1'; end if; --5
      if clk_cnt= 170000 then UART_RX<='0'; end if; --6
      if clk_cnt= 180000 then UART_RX<='0'; end if; --7
      if clk_cnt= 190000 then UART_RX<='1'; end if; --stop bit
      -- receive "+"=2Bh
      if clk_cnt= 200000 then UART_RX<='0'; end if; --start bit
      if clk_cnt= 210000 then UART_RX<='1'; end if; --0
      if clk_cnt= 210000 then UART_RX<='1'; end if; --1
      if clk_cnt= 220000 then UART_RX<='0'; end if; --2
      if clk_cnt= 230000 then UART_RX<='1'; end if; --3
      if clk_cnt= 240000 then UART_RX<='0'; end if; --4
      if clk_cnt= 250000 then UART_RX<='1'; end if; --5
      if clk_cnt= 260000 then UART_RX<='0'; end if; --6
      if clk_cnt= 270000 then UART_RX<='0'; end if; --7
      if clk_cnt= 290000 then UART_RX<='1'; end if; --stop bit
      -- receive "5"=35h
      if clk_cnt= 300000 then UART_RX<='0'; end if; --start bit
      if clk_cnt= 310000 then UART_RX<='1'; end if; --0
      if clk_cnt= 310000 then UART_RX<='0'; end if; --1
      if clk_cnt= 320000 then UART_RX<='1'; end if; --2
      if clk_cnt= 330000 then UART_RX<='0'; end if; --3
      if clk_cnt= 340000 then UART_RX<='1'; end if; --4
      if clk_cnt= 350000 then UART_RX<='1'; end if; --5
      if clk_cnt= 360000 then UART_RX<='0'; end if; --6
      if clk_cnt= 370000 then UART_RX<='0'; end if; --7
      if clk_cnt= 390000 then UART_RX<='1'; end if; --stop bit
      -- receive "ENTER"=0Dh
      if clk_cnt= 400000 then UART_RX<='0'; end if; --start bit
      if clk_cnt= 410000 then UART_RX<='1'; end if; --0
      if clk_cnt= 410000 then UART_RX<='0'; end if; --1
      if clk_cnt= 420000 then UART_RX<='1'; end if; --2
      if clk_cnt= 430000 then UART_RX<='1'; end if; --3
      if clk_cnt= 440000 then UART_RX<='0'; end if; --4
      if clk_cnt= 450000 then UART_RX<='0'; end if; --5
      if clk_cnt= 460000 then UART_RX<='0'; end if; --6
      if clk_cnt= 470000 then UART_RX<='0'; end if; --7
      if clk_cnt= 490000 then UART_RX<='1'; end if; --stop bit
      --------------------------------------------------------
      if clk_cnt= 500000 then wait; end if;
   end process;
end Behavioral;
