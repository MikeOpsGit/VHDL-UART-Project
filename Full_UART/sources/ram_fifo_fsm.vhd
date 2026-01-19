library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RAM_FIFO_FSM is
    port (
        -- System Parameters
        clk, reset : in std_logic;
        
        -- Debug
        Current_State : out std_logic_vector(1 downto 0);
        Debug_Register : out std_logic_vector(7 downto 0);
        counter: out std_logic_vector(3 downto 0);
        Debug_Input : out std_logic_vector(7 downto 0);
        Debug_Output : out std_logic;
        
        -- FIFO Side
        DataOut : out std_logic;
        Move_Write_Ptr : out std_logic;
        FIFO_full : in std_logic;
        
        -- RAM
        DataIn : in std_logic_vector(7 downto 0);
        
        -- Classifier
        RAM_Empty : in std_logic;
        Move_Read_Out : out std_logic
    );
end entity RAM_FIFO_FSM;

architecture Behavioral of RAM_FIFO_FSM is
    -- States
    type state_type is (Idle, Receive_Data, Send_Data, Delay_and_Flag, Delay_and_Flag_2);
    signal state_reg, state_next: state_type;
	
    -- Data
    signal data_reg, data_next : std_logic_vector(7 downto 0);
	
	-- Counters
    signal bits_sent_count_reg, bits_sent_count_next: unsigned(3 downto 0);

begin
    -- Debug Assignments
    Debug_Register <= data_reg;
    counter <= std_logic_vector(bits_sent_count_reg);
    Debug_Input <= DataIn;
    
    ------------------------------------------------------------
    -- Clock Logic
    process(clk, reset) -- FSMD state and data regs.
    begin
        if (reset = '1') then
			-- Registers
            data_reg <= (others => '0');
			
			-- States
            state_reg <= Idle;
            
            -- Counters
            bits_sent_count_reg <= (others => '0');
        elsif rising_edge(clk) then
			-- Registers
            data_reg <= data_next;
			
			-- States
            state_reg <= state_next;
            
            -- Counters
            bits_sent_count_reg <= bits_sent_count_next;
        end if;
    end process;
	------------------------------------------------------------
	-- Dataflow FSM
	process (state_reg, data_reg, DataIn, RAM_Empty)
    begin
        -- Initialize next state to what the current state is
        state_next <= state_reg;
        data_next <= data_reg;
        bits_sent_count_next <= bits_sent_count_reg;
        
        -- Pulse Initialization
        Move_Write_Ptr <= '0';
        Move_Read_Out <= '0';

        case state_reg is
            when Idle =>
                state_next <= Receive_Data;
            
            when Receive_Data =>
                Current_State <= "00";
                if RAM_Empty = '0' then
					-- Load in bit
					data_next <= DataIn;
					
					-- Move RAM Read ptr
					Move_Read_Out <= '1';
					
					-- Reset Counters
					bits_sent_count_next <= (others => '0');
					
					state_next <= Send_Data;
					
				end if;
				
            when Send_Data =>
                Current_State <= "01";
                
                -- Send a bit if FIFO not full
				if FIFO_full  = '0' then
                    -- Set Flag
                    Move_Write_Ptr <= '1';
                
				    -- Output Current Data
                    DataOut <= data_reg(data_reg'low);
                    Debug_Output <= data_reg(data_reg'low);
					
					if (bits_sent_count_reg /= 8) then
                            bits_sent_count_next <= bits_sent_count_reg + 1;
                    end if;
                
                    -- Determine Next State
                    --if bits_sent_count_reg = 8 then
                        --state_next <= Idle;
                    --end if;
                    state_next <= Delay_and_Flag;
					
                end if;
            
            when Delay_and_Flag =>
                -- Keep Flag
                Move_Write_Ptr <= '1';
                
                state_next <= Delay_and_Flag_2;
                
            when Delay_and_Flag_2 =>
                -- Keep Flag
                Move_Write_Ptr <= '1';
                    
                -- Shift Next Data
                data_next <= '0' & data_next(7 downto 1);
                
                -- Output Current Data
                DataOut <= data_reg(data_reg'low);
                Debug_Output <= data_reg(data_reg'low);
                
                -- Increment Counter
                if bits_sent_count_reg = 8 then
                    state_next <= Idle;
                else
                    state_next <= Send_Data;
                end if;
            
        end case;
    end process;

end architecture Behavioral;

-- Dataflow FSM
    -- Load data
        -- If RAM_Empty = '0'
            -- Pull data from DataIn into internal 8 bit register
            
    -- Send data
        -- If FIFO_full = '0' and bits still left in Register
            -- Set DataOut to MSB of register
            -- Shift Register Left
            -- Set Move_Write_Ptr <= '1' for 1 clock cycle