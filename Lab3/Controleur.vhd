LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY Controleur IS
	Port(
	MSC, SSC : IN STD_LOGIC_VECTOR(3 downto 0);
	SSCS : IN STD_LOGIC;
	HorlogeG, ResetG : IN STD_LOGIC;
	MSTL, SSTL : OUT STD_LOGIC_VECTOR (2 downto 0);
	BCD1, BCD2 : OUT STD_LOGIC_VECTOR (3 downto 0)
	--test signals
	--TMSCstatus, TSSCstatus, TYCstatus : OUT STD_LOGIC_VECTOR(3 downto 0);
	--TMSCstart, TMSCdone,TSSCstart,TSSCdone,TYCstart, TYcdone, TY0, TY1 : OUT STD_LOGIC
	
	);
END Controleur;

ARCHITECTURE rtl OF Controleur IS
	Signal vcc, gnd : STD_LOGIC;
	Signal X1, X0, Y1, notY1, Y0, notY0, TD, MSCdone, MSCstart, SSCdone, SSCstart, YC, YCstart, compMainEq, compMainGt, compSecEq, compSecGt, SSCSclean: STD_LOGIC;
	Signal YCstatus, MSCstatus, SSCstatus, MainBCD, SecBCD : STD_LOGIC_VECTOR(3 downto 0);
	constant YTime : std_logic_vector(3 downto 0) := B"0011";--SET THE TIME FOR YELLOW LIGHTS 
	
	
	COMPONENT enardFF_2
		PORT(
			i_resetBar	: IN	STD_LOGIC;
			i_d		: IN	STD_LOGIC;
			i_enable	: IN	STD_LOGIC;
			i_clock		: IN	STD_LOGIC;
			o_q, o_qBar	: OUT	STD_LOGIC);
	END COMPONENT;
	
	COMPONENT fourBitCounter
		PORT(
		  i_clock   : IN  STD_LOGIC;
        i_resetBar: IN  STD_LOGIC;
        o_count   : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
		);
	END COMPONENT;
	COMPONENT fourBitComparator
		PORT(
		i_Ai, i_Bi			: IN	STD_LOGIC_VECTOR(3 downto 0);
		o_GT, o_LT, o_EQ		: OUT	STD_LOGIC);
	END COMPONENT;
	COMPONENT debouncer
	PORT(
		i_raw			: IN	STD_LOGIC;
		i_clock			: IN	STD_LOGIC;
		o_clean			: OUT	STD_LOGIC);
	END COMPONENT;
	COMPONENT n4BitAdderSubber
		PORT(
		  AddSubCtrl   : IN  STD_LOGIC;
        x            : IN  STD_LOGIC_VECTOR(3 downto 0);
        y            : IN  STD_LOGIC_VECTOR(3 downto 0);
        Sum          : OUT STD_LOGIC_VECTOR(3 downto 0);
        CarryOut 		: OUT STD_LOGIC;
        ZeroOut      : OUT STD_LOGIC;
        OverflowOut  : OUT STD_LOGIC		
		);
	END COMPONENT;
	
	BEGIN
		
		SensorDebouncer: debouncer
			PORT MAP(
				i_raw => SSCS,
				i_clock => HorlogeG,
				o_clean => SSCSclean
			);
				
		YellowCounter: fourBitCounter
			PORT MAP(
				i_clock =>HorlogeG and YCstart,
				i_resetBar => not(YCstart) xOR not(ResetG),
				o_count =>YCstatus
			);
		YellowComp: fourBitComparator
			PORT MAP(
			i_Ai => YCstatus,
			i_Bi => YTime,		
			o_GT => YC
			);
			
		MainCounter: fourBitCounter
			PORT MAP(
				i_clock =>HorlogeG and MSCstart and not(MSCdone),
				i_resetBar => not(ResetG) XOR (Y0),
				o_count =>MSCstatus
			);
			
		MainComp: fourBitComparator
			PORT MAP(
			i_Ai => MSCstatus,
			i_Bi => MSC,		
			o_GT => compMainGt,
			o_EQ => compMainEq
			);
			
		SideCounter: fourBitCounter
			PORT MAP(
				i_clock =>HorlogeG and SSCstart,
				i_resetBar => not(SSCstart) XOR not(ResetG),
				o_count =>SSCstatus
			);
		SideComp: fourBitComparator
			PORT MAP(
			i_Ai => SSCstatus,
			i_Bi => SSC,		
			o_GT => compSecGt,
			o_EQ => compSecEq
			);
		
			
		
		--STATE REGISTERS
		D1: enardFF_2
			PORT MAP(
				i_resetBar => not(ResetG),
				i_d => X1,
				i_enable => vcc,
				i_clock => HorlogeG and (SSCdone or YC), --can only change state if timers are done
				o_q => Y1,
				o_qBar => notY1);
			
			
		D0: enardFF_2
			PORT MAP(
				i_resetBar => not(ResetG),
				i_d => X0,
				i_enable=>vcc,
				i_clock => HorlogeG,-- and (SSCdone or MSCdone or YC),
				o_q => Y0,
				o_qBar => notY0);
					
		--downcount to upcount conversion
		Main: n4BitAdderSubber
			PORT MAP(
				  AddSubCtrl  => '1',
				  x           => MSC,
				  y           => MSCstatus,
				  Sum         => MainBCD
				 );
		Sec: n4BitAdderSubber
			PORT MAP(
				  AddSubCtrl  => '1',
				  x           => SSC,
				  y           => SSCstatus,
				  Sum         => SecBCD
				 );
				 
		--Outputs
		MSTL(2) <= notY0 and notY1;
		MSTL(1) <= Y0 and notY1;
		MSTL(0) <= Y1;
		
		SSTL(2) <= Y0 and Y1;
		SSTL(1) <= notY0 and Y1;
		SSTL(0) <= notY1;
		
		--drivers
		vcc <= '1';
		gnd <= '0';
		X1 <= ((Y0)and((not(TD))or(Y1)))or((Y0)and(TD));
		X0 <= ((notY0)and(notY1)and(SSCSclean)and(MSCdone)) or ((notY1)and(Y0)) or ((Y1)and(Y0)and(not(TD)));
		MSCstart <= notY0 and notY1; --if in s0
		SSCstart <= Y0 and Y1; --if in s2
		YCstart  <= Y0 xor Y1; --if in s1 or s3
		MSCdone <= compMainEq or compMainGt;
		SSCdone <= compSecEq or compSecGt;
		--BCD1 <= MainBCD; --DOWNCOUNT (from ssc to 0, stays at ssc)
		--BCD2 <= SecBCD;--DOWNCOUNT (from ssc to 0, stays at ssc)
		BCD1 <= MSCstatus; --UPCOUNT (from 0 to ssc, stays at 0)
		BCD2 <= SSCstatus; --UPCOUNT (from 0 to ssc, stays at 0)
		
		--test drivers
		--TMSCstatus <= MSCstatus;
		--TSSCstatus <= SSCstatus;
		--TYCstatus <= YCstatus;
		--TMSCstart <= MSCstart;
		--TMSCdone <= MSCdone;
		--TSSCstart <= SSCstart;
		--TSSCdone <= SSCdone;
		--TYCstart <= YCstart;
		--TYcdone <= YC;
		--TY0 <= Y0;
		--TY1 <= Y1;
	
		
	PROCESS(Y0,Y1)
	BEGIN
		IF (Y0='1' and Y1='1')THEN
		TD <= SSCdone;
		ELSE
		TD <= YC;
		END IF;
	END PROCESS;
			
end rtl;
	