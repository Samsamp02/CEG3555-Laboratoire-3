LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY n4BitAdderSubber IS
    GENERIC (
        N : integer := 4
    );
    PORT(
        AddSubCtrl   : IN  STD_LOGIC;
        x            : IN  STD_LOGIC_VECTOR(N-1 downto 0);
        y            : IN  STD_LOGIC_VECTOR(N-1 downto 0);
        Sum          : OUT STD_LOGIC_VECTOR(N-1 downto 0);
        CarryOut  : OUT STD_LOGIC;
        ZeroOut      : OUT STD_LOGIC;
        OverflowOut  : OUT STD_LOGIC
    );
END n4BitAdderSubber;

ARCHITECTURE rtl OF n4BitAdderSubber IS
    SIGNAL y_mod 		: STD_LOGIC_VECTOR(N-1 downto 0);
	 SIGNAL int_Carry : STD_LOGIC_VECTOR(N downto 0);
    SIGNAL int_Sum   : STD_LOGIC_VECTOR(N-1 downto 0);
    COMPONENT oneBitAdder
        PORT(
            i_CarryIn  : IN  STD_LOGIC;
            i_Xi, i_Yi : IN  STD_LOGIC;
            o_Sum      : OUT STD_LOGIC;
            o_CarryOut : OUT STD_LOGIC
        );
    END COMPONENT;
BEGIN
-- XOR y with AddSubCtrl to invert y when subtracting
    y_mod <= y XOR (N-1 downto 0 => AddSubCtrl);
    int_Carry(0) <= AddSubCtrl;

    GEN_ADDER: FOR i IN 0 TO N-1 GENERATE
        gen_OneBitAdders: oneBitAdder
            PORT MAP(
                i_CarryIn   => int_Carry(i),
                i_Xi        => x(i),
                i_Yi        => y_mod(i),
                o_Sum       => int_Sum(i),
                o_CarryOut  => int_Carry(i+1)
            );
    END GENERATE GEN_ADDER;

    ZeroOut     <= NOT(int_Sum(3) OR int_Sum(2) OR int_Sum(1) OR int_Sum(0));
    OverflowOut <= int_Carry(4) XOR int_Carry(4-1);
    -- Outputs
    Sum         <= int_Sum;
    CarryOut <= int_Carry(4);

END rtl;
