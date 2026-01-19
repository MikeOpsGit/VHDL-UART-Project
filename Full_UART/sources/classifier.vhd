library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity classification_engine is
generic(
    W : integer := 8
);
Port (
    -- System Parameters
    clk, reset : in std_logic;
    
    -- Debug
    state : out std_logic_vector (1 downto 0);
    Debug_Input : out std_logic_vector(W-1 downto 0);
    Debug_empty_tx : out std_logic;
    Debug_Next_Classify : out std_logic_vector(W-1 downto 0);
    W_RAM_Ptr : out std_logic_vector(2 downto 0);
    R_RAM_Ptr : out std_logic_vector(2 downto 0);
    Debug_move_readin : out std_logic;
    
    -- Misc
    data_in : in std_logic_vector(W-1 downto 0);
    data_out : out std_logic_vector(W-1 downto 0);
    read_addr : out std_logic_vector(1 downto 0);
    write_addr : out std_logic_vector(1 downto 0);
    move_readin : in std_logic;
    move_readout : out std_logic;
    enable_write : out std_logic;
    empty_tx : out std_logic;
    empty_rx : in std_logic
);
end classification_engine;

architecture Behavioral of classification_engine is
    -- Classified Signal
    signal s_reg, s_next: std_logic_vector(W-1 downto 0);
    
    -- RAM Address Counter
    signal write_count_reg,  write_count_next: std_logic_vector(2 downto 0); 
    signal read_count_reg,  read_count_next: std_logic_vector(2 downto 0); 
    
    -- Internal RAM Flags
    signal internal_empty :std_logic; 
    signal internal_full :std_logic;
    
    -- Classification State
    type state_type is (classification, send_data, Flag_and_Increment);
    signal state_reg, state_next: state_type;
    
begin
    -- Debug Signals
    Debug_Input <= data_in;
    Debug_Next_Classify <= s_next;
    Debug_empty_tx <= internal_empty;
    W_RAM_Ptr <= write_count_reg;
    R_RAM_Ptr <= read_count_reg;
    Debug_move_readin <= move_readin;
    
    -- Clock Process
    process(clk,reset)
    begin
        if (reset='1') then
            s_reg <= (others => '0');
            write_count_reg <= (others => '0');
            state_reg <= classification;
            read_count_reg <= (others => '0'); 
        end if;
        if (clk'event and clk = '1') then
            s_reg <= s_next;
            state_reg <= state_next;
            write_count_reg <= write_count_next;
            
            if(internal_empty = '0' and move_readin = '1' ) then
                read_count_reg <= read_count_next ;
            end if;
        end if;  
    end process;
    
    -- Output Logic
    read_addr <= read_count_reg(read_count_reg'high - 1 downto 0);
    empty_tx <= internal_empty;
    
		-- Address Outputs
		write_addr <= write_count_reg(1 downto 0);
		read_addr <= read_count_reg(1 downto 0);
    
    -- Empty, Full Flag Logic
    internal_empty <= '1' when write_count_reg(write_count_reg'high) = read_count_reg(read_count_reg'high) and
                      write_count_reg(write_count_reg'high - 1 downto 0) = read_count_reg(read_count_reg'high - 1 downto 0)
                      else '0';
                      
                      
    internal_full <= '1' when write_count_reg(write_count_reg'high) /= read_count_reg(read_count_reg'high) and
                     write_count_reg(write_count_reg'high - 1 downto 0) = read_count_reg(read_count_reg'high - 1 downto 0)
                     else '0';
    
    -- Read Pointer Logic
    read_count_next<= (others => '0') when read_count_reg = "11"
                      else std_logic_vector(to_unsigned(to_integer(unsigned(read_count_reg)) + 1,read_count_reg'length)); 
    
    -- Classification FSM
    process(data_in, s_reg,  write_count_reg, state_reg, empty_rx)
    begin
    -- State Initialization
    state_next <= state_reg;
    write_count_next <= write_count_reg;
    
    -- Pulse Initialization
    enable_write <= '0';
    move_readout <= '0';
    
    case state_reg is
        when classification => 
            state <="00";
            
            if empty_rx = '0' then
                if (data_in >= x"00" and data_in <= x"55") then  -- 0 to 85
                    s_next <= "00000001";
                elsif(data_in >= x"56" and data_in <= x"AA") then -- 85-170
                    s_next <= "00000010";  
                elsif( data_in >= x"AB" and data_in <= x"FF") then -- 170-255
                    s_next <= "00000011";
                else 
                    s_next <= "00000100";
                end if;
              
                state_next <= send_data;
            end if;
            
        when send_data  =>
            state<= "01";
            
            if internal_full = '0' then
                -- Send Data
                data_out <= s_reg;
                
                state_next <= Flag_and_Increment;
            end if;
                
        when Flag_and_Increment =>
            state<= "11";
            
            -- Flag
            enable_write <= '1';
            move_readout <= '1';
            
            -- Increment Write_Ptr
            if write_count_next = "111" then
                write_count_next <= (others => '0');
            else
                write_count_next <= std_logic_vector(to_unsigned(to_integer(unsigned(write_count_reg)) + 1,write_count_next'length));
            end if;
            
            state_next <= classification;
            
    end case;
    end process;         

end Behavioral;