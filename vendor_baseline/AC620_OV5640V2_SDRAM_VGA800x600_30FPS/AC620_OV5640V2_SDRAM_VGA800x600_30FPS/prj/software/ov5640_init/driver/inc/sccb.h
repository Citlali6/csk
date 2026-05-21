#ifndef __SCCB_H
#define __SCCB_H

#include <stdint.h>

#define OV7725 1
#define OV7670 2
#define OV5640 3
#define OV5642 4
#define UNKNOWN 255

#define SCCB_ID   			0X78  			//OV5642µÄID

///////////////////////////////////////////
void SCCB_Init(uint32_t freq, uint8_t IEN);
uint8_t SCCB_WR_Reg(uint8_t RegAddrH, uint8_t RegAddrL, uint8_t Data);
uint8_t SCCB_RD_Reg(uint8_t regH, uint8_t regL);

#endif













