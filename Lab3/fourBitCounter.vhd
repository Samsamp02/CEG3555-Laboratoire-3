LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
ENTITY fourBitCounter IS
    PORT(
        i_clock   : IN  STD_LOGIC;
        i_resetBar: IN  STD_LOGIC;
        o_count   : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
    );
END fourBitCounter;
ARCHITECTURE rtl OF fourBitCounter IS
    SIGNAL int_q, int_notq : STD_LOGIC_VECTOR(3 DOWNTO 0);

    COMPONENT enARdFF_2
        PORT(
            i_resetBar : IN  STD_LOGIC;
            i_d        : IN  STD_LOGIC;
            i_enable   : IN  STD_LOGIC;
            i_clock    : IN  STD_LOGIC;
            o_q, o_qBar: OUT STD_LOGIC
        );
    END COMPONENT;
BEGIN
    -- LSB toggles every clock
    ff0: enARdFF_2
        PORT MAP(i_resetBar => i_resetBar,
                 i_d => int_notq(0),
                 i_enable => '1',
                 i_clock => i_clock,
                 o_q => int_q(0),
                 o_qBar => int_notq(0));

    -- bit1 toggles when bit0 = 1
    ff1: enARdFF_2
        PORT MAP(i_resetBar => i_resetBar,
                 i_d => int_notq(1),
                 i_enable => int_q(0),
                 i_clock => i_clock,
                 o_q => int_q(1),
                 o_qBar => int_notq(1));

    -- bit2 toggles when bit1 = 1 and bit0 = 1
    ff2: enARdFF_2
        PORT MAP(i_resetBar => i_resetBar,
                 i_d => int_notq(2),
                 i_enable => (int_q(0) AND int_q(1)),
                 i_clock => i_clock,
                 o_q => int_q(2),
                 o_qBar => int_notq(2));
	-- bit3 toggles when bit2 = 1 and bit1 = 1 and bit0 = 1
    ff3: enARdFF_2
        PORT MAP(i_resetBar => i_resetBar,
                 i_d => int_notq(3),
                 i_enable => (int_q(0) AND int_q(1) AND int_q(2)),
                 i_clock => i_clock, 
                 o_q => int_q(3),
                 o_qBar => int_notq(3));
					  

    o_count <= int_q;
END rtl;
