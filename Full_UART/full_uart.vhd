library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_uart is
    port(
        -- System Parameters
        clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
        rx: in std_logic; -- receiver current input bit value
        
        -- Outputs
        dataOut: out std_logic;
        
        -- debug
        state : out std_logic_vector(1 downto 0);
        Oversample_clk : out std_logic;
        
        Counter : out std_logic_vector(5 downto 0);
        
        Empty_Flag : out std_logic;
        Full_Flag : out std_logic;
        
        Write_Pulse : out std_logic;
        Read_Pulse : out std_logic;
        
        Data_Set_1 : out std_logic_vector(7 downto 0);
        Data_Set_2 : out std_logic_vector(7 downto 0);
        Data_Set_3 : out std_logic_vector(7 downto 0);
        Data_Single_1 : out std_logic;
        
        R_Ptr : out std_logic_vector(3 downto 0);
        W_Ptr : out std_logic_vector(3 downto 0)
        
    );
end full_uart;

architecture structural of full_uart is
    -- Baud Generator
    constant N: integer := 6; -- Number of bits in counter
    constant M: integer := 33; -- Max count number, count up to this number
    component baud_Gen is
        generic(
                N: integer := 6; -- Number of bits in counter
                M: integer := 33 -- Max count number, count up to this number
        );
        port(
                clk, reset: in std_logic;
                max_tick: out std_logic;
                q: out std_logic_vector(N-1 downto 0)
        );
    end component;
    
    -- Receiver
    constant DBIT: integer := 8; -- Number of Data Bits in Frame
    constant SB_TICK: integer := 16; -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
    
    component receiver is
        generic(
            DBIT: integer := 8; -- Number of Data Bits in Frame
            SB_TICK: integer := 16 -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
        );
        port(
            -- System Parameters
            clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
            rx: in std_logic; -- receiver current input bit value
            s_tick: in std_logic; -- Oversampled Baud Gen output
            
            -- Outputs
            --dout: out std_logic_vector(7 downto 0); -- vector output
            dout: out std_logic; -- bit output
            rx_done_tick : out std_logic;
        
            -- debug
            main_state : out std_logic_vector(1 downto 0);
            Oversample_clk : out std_logic;
            sample_count : out unsigned(5 downto 0);
            Debug_Register : out std_logic_vector(7 downto 0);
            
            -- Inputs
            FIFO_full: in std_logic -- 1 if FIFO reports full
            
        );
    end component;
    
    -- FIFO
    component FIFO_Buffer is
    port (
        -- System Parameters
        clk, reset : in std_logic;
        
        -- Debug
        registry : out std_logic_vector(7 downto 0);
        write : out std_logic_vector(3 downto 0);
        read : out std_logic_vector(3 downto 0);
        Move_Read_FSM_Debug : out std_logic;
        Debug_Empty : out std_logic;
        Debug_Full : out std_logic;
        Write_Pulse : out std_logic;
        state : out std_logic_vector(1 downto 0);
        
        -- Rx Side
        dataIn : in std_logic;
        Move_Write_Rx : in std_logic;
        full : out std_logic;
        
        -- FSM Side
        dataOut : out std_logic;
        Move_Read_FSM : in std_logic;
        empty : out std_logic
    );
    end component FIFO_Buffer;
    
    -- FIFO RAM FSM
    component FIFO_RAM_FSM is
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
    end component FIFO_RAM_FSM;
    
    -- RAM
    component ram is   
    port (
                -- System Parameters
                clk, reset : in std_logic;
                
                -- Debug
                Debug_Input : out std_logic_vector(7 downto 0);
                Debug_Enable : out std_logic;
                
                -- FSM Side
                Write : in std_logic_vector(7 downto 0);
                Write_Address : in std_logic_vector(1 downto 0);
                Read_Address : in std_logic_vector(1 downto 0);
                Enable_Write : in std_logic;
                
                -- Classifier Side
                dataOut : out std_logic_vector(7 downto 0)
    );
    end component;
    
    -- Classifier
    constant W: integer := 8;
    
    component classification_engine is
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
    end component;
    
    -- RAM FIFO FSM
    component RAM_FIFO_FSM is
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
    end component;
    
    -- Transmitter
    component transmitter is
    generic(
        DBIT: integer := 8; -- Number of Data Bits in Frame
        SB_TICK: integer := 16 -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
    );
    port(
        -- System Parameters
        clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
        s_tick: in std_logic; -- Oversampled Baud Gen output
        
        -- debug
        main_state : out std_logic_vector(1 downto 0);
        Oversample_clk : out std_logic;
        sample_count : out std_logic_vector(5 downto 0);
        Debug_Register : out std_logic_vector(7 downto 0);
		
		-- Inputs
		din: in std_logic; -- data bits input
        FIFO_Empty: in std_logic; -- if FIFO reports full
        
        -- Outputs
		tx: out std_logic; -- transmitter current output bit value
        tx_done_tick : out std_logic
        
    );
    end component;

    -- Connecting signals
        -- Baud
           signal baud_clk : std_logic;
           
        -- RX
            -- Receiver => FIFO
            signal Data_Rx_FIFO : std_logic;
            signal Write_Rx_FIFO : std_logic;
            signal Full_FIFO_Rx : std_logic;
            
            -- FIFO => FSM
            signal Data_FIFO_FSM : std_logic;
            signal Read_FSM_FIFO : std_logic;
            signal Empty_FIFO_FSM : std_logic;
            
            -- FSM => RAM
            signal Enable_FSM_RAM : std_logic;
            signal Data_FSM_RAM : std_logic_vector(7 downto 0);
            signal WriteAddr_FSM_RAM : std_logic_vector(1 downto 0);
            signal ReadAddr_FSM_RAM : std_logic_vector(1 downto 0);
            
            -- RAM, FSM => Classifier
            signal Data_RAM_Classifier : std_logic_vector(7 downto 0);
            signal Read_Classifier_FSM : std_logic;
            signal Empty_FSM_Classifier : std_logic;
            
        -- TX
            -- Classifer => RAM, FSM
            signal Enable_Classifier_RAM : std_logic;
            signal Empty_Classifier_FSM : std_logic;
            signal Read_FSM_Classifier : std_logic;
            signal WriteAddr_Classifier_RAM : std_logic_vector(1 downto 0);
            signal ReadAddr_Classifier_RAM : std_logic_vector(1 downto 0);
            signal Data_Classifier_RAM : std_logic_vector(7 downto 0);
            
            -- RAM => FSM
            signal Data_RAM_FSM : std_logic_vector(7 downto 0);
            
            -- FSM => FIFO
            signal Full_FIFO_FSM : std_logic;
            signal Write_FSM_FIFO : std_logic;
            signal Data_FSM_FIFO : std_logic;
            
            -- FIFO => Transmitter
            signal Empty_FIFO_Tx : std_logic;
            signal Read_Tx_FIFO : std_logic;
            signal Data_FIFO_Tx : std_logic;
	
	-- debug signals
	
begin
	-- Baud Generator
    baud_gen_inst : baud_Gen generic map (N => N, M => M)
                                port map (clk => clk, reset => reset, max_tick => baud_clk, q => open);
    
    -- Receiver
    receiver_inst : receiver generic map(DBIT => DBIT, SB_TICK => SB_TICK)
                                port map(clk => clk, reset => reset, rx => rx, s_tick => baud_clk,
                                         dout => Data_Rx_FIFO, rx_done_tick => Write_Rx_FIFO,
                                         main_state => open, Oversample_clk => Oversample_clk, sample_count => open,
                                         FIFO_full => Full_FIFO_Rx, Debug_Register => Data_Set_1);
    
    -- Rx FIFO
    rx_fifo_inst : FIFO_Buffer port map (clk => clk, reset => reset, registry => open, write => open, read => open,
                                         dataIn => Data_Rx_FIFO, Move_Write_Rx => Write_Rx_FIFO, full => Full_FIFO_Rx,
                                         dataOut => Data_FIFO_FSM, Move_Read_FSM => Read_FSM_FIFO, empty => Empty_FIFO_FSM,
                                         Move_Read_FSM_Debug => open, Debug_Empty => open, state => open, Write_Pulse => open, Debug_Full => open);
    
    -- Rx FSM
    fifo_ram_fsm_inst : FIFO_RAM_FSM port map (clk => clk, reset => reset,
    
                                               Internal_Register => open, Internal_Register_next => open,
                                               state => open, bits_received_count => open,
                                               Debug_Write_Ptr => open, Debug_Read_Ptr => open, Debug_Empty => open, Debug_Input => open,
                                               
                                               DataIn => Data_FIFO_FSM, Move_Read_Out => Read_FSM_FIFO, FIFO_Empty => Empty_FIFO_FSM,
                                               Enable_Write => Enable_FSM_RAM, DataOut => Data_FSM_RAM, Write_Address => WriteAddr_FSM_RAM,
                                               Read_Address => ReadAddr_FSM_RAM, Move_Read_In => Read_Classifier_FSM, RAM_Empty => Empty_FSM_Classifier);
    
    -- Rx RAM
    rx_ram_inst : ram port map (clk => clk, reset => reset, Write => Data_FSM_RAM, Write_Address => WriteAddr_FSM_RAM, Read_Address => ReadAddr_FSM_RAM,
                                Enable_Write => Enable_FSM_RAM, dataOut => Data_RAM_Classifier,
                                Debug_Input => open, Debug_Enable => open);
    
    -- Classifier
    classifier_inst : classification_engine generic map  (W => W)
                                                port map (clk => clk, reset => reset, data_in => Data_RAM_Classifier, data_out => Data_Classifier_RAM,
                                                          read_addr => ReadAddr_Classifier_RAM, write_addr => WriteAddr_Classifier_RAM, move_readin => Read_FSM_Classifier,
                                                          move_readout => Read_Classifier_FSM, enable_write => Enable_Classifier_RAM, empty_tx => Empty_Classifier_FSM,
                                                          empty_rx => Empty_FSM_Classifier,
                                                          state => open, Debug_Input => open, Debug_empty_tx => open,
                                                          Debug_Next_Classify => open, W_RAM_Ptr => open, R_RAM_Ptr => open, Debug_move_readin => open);
    
    
    -- Tx RAM
    tx_ram_inst : ram port map (clk => clk, reset => reset, Write => Data_Classifier_RAM, Write_Address => WriteAddr_Classifier_RAM, Read_Address => ReadAddr_Classifier_RAM,
                                Enable_Write => Enable_Classifier_RAM, dataOut => Data_RAM_FSM,
                                Debug_Input => open, Debug_Enable => open);
    
    -- Tx FSM
    ram_fifo_fsm_inst : RAM_FIFO_FSM port map (clk => clk, reset => reset, DataOut => Data_FSM_FIFO, Move_Write_Ptr => Write_FSM_FIFO, FIFO_full => Full_FIFO_FSM,
                                               DataIn => Data_RAM_FSM, RAM_Empty => Empty_Classifier_FSM, Move_Read_Out => Read_FSM_Classifier,
                                               Current_State => open, Debug_Register => open, counter => open, Debug_Input => open,
                                               Debug_Output => open);
    
    -- Tx FIFO
    tx_fifo_inst : FIFO_Buffer port map (clk => clk, reset => reset, registry => open, write => open, read => open,
                                         dataIn => Data_FSM_FIFO, Move_Write_Rx => Write_FSM_FIFO, full => Full_FIFO_FSM,
                                         dataOut => Data_FIFO_Tx, Move_Read_FSM => Read_Tx_FIFO, empty => Empty_FIFO_Tx,
                                         Move_Read_FSM_Debug => open, Debug_Empty => open, state => open, Write_Pulse => open, Debug_Full => open);
    
    -- Transmitter
    transmitter_inst : transmitter generic map(DBIT => DBIT, SB_TICK => SB_TICK)
                                      port map(clk => clk, reset => reset, s_tick => baud_clk,
                                               main_state => open, sample_count => Counter,
                                               din => Data_FIFO_Tx, FIFO_Empty => Empty_FIFO_Tx, tx => dataOut, tx_done_tick => Read_Tx_FIFO,
                                               Debug_Register => Data_Set_2);
    
    
end structural;
