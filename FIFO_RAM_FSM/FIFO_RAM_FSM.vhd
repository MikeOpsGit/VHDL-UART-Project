library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FIFO_RAM_FSM is
port (
    -- System Parameters
    clk, reset : in std_logic;
    
    -- Debug
    Internal_Register : out std_logic_vector(7 downto 0);
    Internal_Register_next : out std_logic_vector(7 downto 0);
    state : out std_logic_vector(1 downto 0);
    bits_received_count : out std_logic_vector(3 downto 0);
    Debug_Write_Ptr : out std_logic_vector(1 downto 0);
    Debug_Read_Ptr : out std_logic_vector(1 downto 0);
    Debug_Empty : out std_logic;
    Debug_Input : out std_logic;

    -- FIFO Side
    DataIn : in std_logic;
    Move_Read_Out : out std_logic;
    FIFO_Empty : in std_logic;
    
    -- RAM
    Enable_Write : out std_logic;
    DataOut : out std_logic_vector(7 downto 0);
    Write_Address : out std_logic_vector(1 downto 0);
    
    -- Classifier
    Read_Address : out std_logic_vector(1 downto 0);
    Move_Read_In : in std_logic;
    RAM_Empty : out std_logic
    
);
end entity FIFO_RAM_FSM;

architecture Behavioral of FIFO_RAM_FSM is
    -- States
    type state_type is (Receive_Data, Send_Data, Flag_Increment_and_Reset);
    signal state_reg, state_next: state_type;
	
    -- Pointers
    signal write_pointer_reg, write_pointer_next: std_logic_vector(2 downto 0);
    signal read_pointer_reg, read_pointer_next: std_logic_vector(2 downto 0);
	
	-- Counters
    signal bits_received_count_reg, bits_received_count_next: unsigned(3 downto 0); -- Number of bits received Counter
	
    -- Data
    signal data_reg, data_next : std_logic_vector(7 downto 0);
	
	-- Misc Signals
    signal internal_empty : std_logic;
	signal internal_full : std_logic;
    
begin
    -- Debug Assignments
    Internal_Register <= data_reg;
    Internal_Register_next <= data_next;
    
    bits_received_count <= std_logic_vector(bits_received_count_reg);
    
    Debug_Write_Ptr <= write_pointer_reg(1 downto 0);
    Debug_Read_Ptr <= read_pointer_reg(1 downto 0);
    
    Debug_Empty <= FIFO_Empty;
    
    Debug_Input <= DataIn;

    ------------------------------------------------------------
    -- Clock Logic
    process(clk, reset) -- FSMD state and data regs.
    begin
        if (reset = '1') then
			-- Pointers
            read_pointer_reg <= (others => '0');
            write_pointer_reg <= (others => '0');
			
			-- Counters
			bits_received_count_reg <= (others => '0');
			
			-- Registers
            data_reg <= (others => '0');
			
			-- States
            state_reg <= Receive_Data;
        elsif rising_edge(clk) then
			-- Pointers
            if (internal_empty = '0') and (Move_Read_In = '1') then
                read_pointer_reg <= read_pointer_next;
            end if;
            write_pointer_reg <= write_pointer_next;
			
			-- Counters
            bits_received_count_reg <= bits_received_count_next;
			
			-- Registers
            data_reg <= data_next;
			
			-- States
            state_reg <= state_next;
        end if;
    end process;
	
	------------------------------------------------------------
	-- Signal Assignments
		-- Empty / Full Logic
		internal_full <= '1' when write_pointer_reg(write_pointer_reg'high) /= read_pointer_reg(read_pointer_reg'high) and
						 write_pointer_reg(write_pointer_reg'high - 1 downto 0) = read_pointer_reg(read_pointer_reg'high - 1 downto 0)
					else '0';
		internal_empty <= '1' when write_pointer_reg(write_pointer_reg'high) = read_pointer_reg(read_pointer_reg'high) and
						  write_pointer_reg(write_pointer_reg'high - 1 downto 0) = read_pointer_reg(read_pointer_reg'high - 1 downto 0)
					else '0';
		
		-- Address Outputs
		Write_Address <= write_pointer_reg(1 downto 0);
		Read_Address <= read_pointer_reg(1 downto 0);
		
		-- Control Outputs
		RAM_Empty <= internal_empty;
		
		-- Read Pointer Logic
		read_pointer_next <= (others => '0') when read_pointer_reg = "111"
							 else std_logic_vector(to_unsigned(to_integer(unsigned(read_pointer_reg)) + 1,read_pointer_next'length));
		
	------------------------------------------------------------
	-- Dataflow FSM
	process (state_reg, bits_received_count_reg, data_reg, DataIn, FIFO_Empty)
    begin
        -- Initialize next state to what the current state is
        state_next <= state_reg;
        bits_received_count_next <= bits_received_count_reg;
		write_pointer_next <= write_pointer_reg;
        data_next <= data_reg;
        
        -- Pulse Initialization
        Enable_Write <= '0';
        Move_Read_Out <= '0';

        case state_reg is
            when Receive_Data =>
                state <= "00";
                if FIFO_Empty = '0' then
					-- Load in bit
					data_next <= DataIn & data_reg(7 downto 1);
					
					-- Move FIFO Read ptr
					Move_Read_Out <= '1';
					
					-- Increment bits received counter, unless at max
					if (bits_received_count_reg /= 8-1) then
						bits_received_count_next <= bits_received_count_reg + 1;
					end if;
					
					-- If 8 bits received goto next state
					if (bits_received_count_reg = 8-1) then
						state_next <= Send_Data;
					end if;
				end if;
				
            when Send_Data =>
                state <= "01";
				if internal_full = '0' then
					-- Send Data
					DataOut <= data_reg;
                    
					state_next <= Flag_Increment_and_Reset;
				end if;
                
            when Flag_Increment_and_Reset =>
                state <= "10";
				-- Flag
				Enable_Write <= '1';
                
                -- Increment Write_Ptr
                if write_pointer_next = "111" then
                    write_pointer_next <= (others => '0');
                else
                    write_pointer_next <= std_logic_vector(to_unsigned(to_integer(unsigned(write_pointer_reg)) + 1,write_pointer_next'length));
                end if;
				
				-- Reset
                bits_received_count_next <= (others => '0');
				
				state_next <= Receive_Data;
				
        end case;
    end process;
            
end architecture Behavioral;

    -- Signal assignments
        -- Write_Address <= write pointer reg
        -- Read_Address <= read pointer reg
    
    -- Dataflow FSM
        -- Initializations
            -- Enable_Write <= '0'
            
        -- Receive Data
            -- load data from DataIn every clock cycle until 8 bits of data loaded into internal register
                -- if FIFO_Empty <= '1', skip that clock cycle
            -- next state <= Send data
        -- Send data
			-- If RAM not full
				-- DataOut <= internal register
				-- next state <= Increment write pointer
        -- Flag and Increment write pointer
            -- Enable_Write <= '1'
            -- Increment write pointer next
            -- next state Receive Data
    
    -- Additional Outputs
        -- If Read pointer = write pointer
            -- RAM_Empty <= '1' else '0'
		-- if Read MSB != Write MSB and others = others
			-- Internal_Full <= '1' else '0'