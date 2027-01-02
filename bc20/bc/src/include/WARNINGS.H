/* WARNINGS.H: the warnings of the compiler, by the letters of the switch -w (WARNING_SWITCH_TABLE): each has 4 bytes there,
   the letters and 1 when it is on */
#ifndef WARNINGS_H
#define WARNINGS_H

extern unsigned char WARNING_SWITCH_TABLE[];
#define WARNING(n)	&WARNING_SWITCH_TABLE[(n) * 4 + 3]	/* where the switch of the warning is */

#ifdef BC30
#define WARN_AMB	0
#define WARN_PIA	1
#define WARN_ASM	2
#define WARN_OBI	3
#define WARN_BBF	4
#define WARN_PRO	5
#define WARN_PRO2	6
#define WARN_CLN	7
#define WARN_CCC	8
#define WARN_USE	9
#define WARN_RNG	10
#define WARN_DSZ	11
#define WARN_ZDI	12
#define WARN_EAS	13
#define WARN_BEI	14
#define WARN_AMP	15
#define WARN_EXT	16
#define WARN_BIG	17
#define WARN_IBC	18
#define WARN_HID	19
#define WARN_IAS	20
#define WARN_NCI	21
#define WARN_SIG	22
#define WARN_DUP	23
#define WARN_UCP	24
#define WARN_RET	25
#define WARN_NST	26
#define WARN_INL	27
#define WARN_EFF	28
#define WARN_PAR	29
#define WARN_RVL	30
#define WARN_OFP	31
#define WARN_OVL	32
#define WARN_PIN	33
#define WARN_ILL	34
#define WARN_PRE	35
#define WARN_DPU	36
#define WARN_RPT	37
#define WARN_RCH	38
#define WARN_LIN	39
#define WARN_LVC	40
#define WARN_LVC2	41
#define WARN_LVC3	42
#define WARN_LVC4	43
#define WARN_STV	44
#define WARN_CPT	45
#define WARN_SUS	46
#define WARN_NOD	47
#define WARN_STU	48
#define WARN_DEF	49
#define WARN_AUS	50
#define WARN_VOI	51
#define WARN_NCF	52
#define WARN_NCF2	53
#define WARN_MPC	54
#define WARN_MPD	55
#else
#define WARN_ATT	0
#define WARN_BBF	1
#define WARN_BDF	2
#define WARN_BEI	3
#define WARN_SCP	4
#define WARN_LIN	5
#define WARN_LVC	6
#define WARN_LVC2	7
#define WARN_LVC3	8
#define WARN_LVC4	9
#define WARN_RET	10
#define WARN_NCI	11
#define WARN_INL	12
#define WARN_OBI	13
#define WARN_OFP	14
#define WARN_OVL	15
#define WARN_PIN	16
#define WARN_OMF	17
#define WARN_PAD	18
#define WARN_DCL	19
#define WARN_AMB	20
#define WARN_AMP	21
#define WARN_PAR	22
#define WARN_ASC	23
#define WARN_ASM	24
#define WARN_BGT	25
#define WARN_PRO	26
#define WARN_PRO2	27
#define WARN_CLN	28
#define WARN_CPT	29
#define WARN_DEF	30
#define WARN_RNG	31
#define WARN_DUP	32
#define WARN_PIA	33
#define WARN_RVL	34
#define WARN_SIG	35
#define WARN_NOD	36
#define WARN_EFF	37
#define WARN_AUS	38
#define WARN_ILL	39
#define WARN_SUS	40
#define WARN_RCH	41
#define WARN_RPT	42
#define WARN_STV	43
#define WARN_VRT	44
#define WARN_BIG	45
#define WARN_UCP	46
#define WARN_USE	47
#define WARN_ZDI	48
#define WARN_BCS	49
#define WARN_STU	50
#define WARN_EXT	51
#define WARN_BFS	52
#define WARN_DPU	53
#define WARN_FDT	54
#define WARN_EAS	55
#define WARN_HID	56
#define WARN_NCF	57
#define WARN_NCF2	58
#define WARN_IAS	59
#endif

#endif
