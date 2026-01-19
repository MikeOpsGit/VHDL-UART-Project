library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram is   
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
end entity ram;

architecture Behavioral of ram is
    type ram_type is array (0 to 3) of std_logic_vector (7 downto 0);
    signal RAM : ram_type := (others => (others => '0'));
begin
    -- Debug Assignments
    Debug_Input <= Write;
    Debug_Enable <= Enable_Write;
    
    -- Clock Logic
    process (clk)
    begin
    if rising_edge(clk) then
        if (Enable_Write = '1') then
            RAM(to_integer(unsigned(Write_Address))) <= Write;
        end if;
    end if;
    end process;
    
    -- Output Logic
    dataOut <= RAM(to_integer(unsigned(Read_Address)));

end Behavioral;