#include <stdint.h>
#include "system.h"
#include "./driver/inc/ov5640.h"
//#include "./driver/inc/ov5642.h"
#include "./driver/inc/sccb.h"
#include "unistd.h"
#include "sys/alt_stdio.h"
#include "altera_avalon_uart_regs.h"
#include "altera_avalon_pio_regs.h"

int main(void)
{
	uint8_t data[4];
	uint32_t i;
	uint8_t error = 2;
	uint8_t CMOS_MODEL;
	uint8_t key = 0x3;
	uint8_t key_pre;

label1:
	CMOS_MODEL = OV5640_Sensor_Init();
	IOWR_ALTERA_AVALON_PIO_DATA(CMOS_INIT_FLAG_BASE, 0);
	usleep(100);
	IOWR_ALTERA_AVALON_PIO_DATA(CMOS_INIT_FLAG_BASE, 1);
	usleep(100);
	if(CMOS_MODEL == OV5640)
	{
		alt_putstr("CMOS Init OK,The Model is OV5640!\n");
	}
	else
	{
		alt_putstr("Can't recognize the Model!\n");
		return 0;
	}
	alt_putstr("You can send a register address to modify the value in it through the serial port\n");
	alt_putstr("For Example: Send 0x78 0x3b 0x00 0x83 in hex format, you can set strobe request ON, Strobe mode: LED3\n");
	alt_putstr("note:0x78 is the id of CMOS, 0x3b 0x00 is one of the register address, 0x83 is the new value\n");
	OV5640_Focus_Init();
//	OV5640_Focus_Constant();

	alt_putstr("You can send a register address to modify the value in it through the serial port\n");
	alt_putstr("For Example: Send 0x78 0x3b 0x00 0x83 in hex format, you can set strobe request ON, Strobe mode: LED3\n");
	alt_putstr("note:0x78 is the id of CMOS, 0x3b 0x00 is one of the register address, 0x83 is the new value\n");

 	while(1)
	{
 		key_pre = key;
 		key = IORD_ALTERA_AVALON_PIO_DATA(PIO_KEY_BASE);
 		if(key_pre != key)
 		{
 			if(key & 0x01){
 	 			SCCB_WR_Reg(0x3b,0x00,0x00);	//闪光灯关
 	 		}
 	 		else{
 	 			SCCB_WR_Reg(0x3b,0x00,0x83);	//闪光灯开
 	 		}


 	 		if(!(key & 0x02)){
 	 			OV5640_Focus_Single();
 	 		}
 		}

 		if(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)	//接收到数据
 		{
 			data[0] = IORD_ALTERA_AVALON_UART_RXDATA(UART_0_BASE);	//读出接收到数据
 			if(data[0] == SCCB_ID)	//是要对5640进行操作
 			{
 				i = 1000000;
 				while((!(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)) && i)//等待接收到数据或者超时溢出
 				{
 					i--;
 				}
 				if(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)//如果接收到数据
 				{
 					data[1] = IORD_ALTERA_AVALON_UART_RXDATA(UART_0_BASE);	//读出接收到数据
 					i = 1000000;
					while((!(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)) && i)//等待接收到数据或者超时溢出
					{
						i--;
					}
					if(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)//如果接收到数据
					{
						data[2] = IORD_ALTERA_AVALON_UART_RXDATA(UART_0_BASE);	//读出接收到数据
						while((!(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)) && i)//等待接收到数据或者超时溢出
						{
							i--;
						}
						if(IORD_ALTERA_AVALON_UART_STATUS(UART_0_BASE) & ALTERA_AVALON_UART_STATUS_RRDY_MSK)//如果接收到数据
						{
							data[3] = IORD_ALTERA_AVALON_UART_RXDATA(UART_0_BASE);	//读出接收到数据
							error = 0;
						}
						else
							error = 1;
					}
					else
						error = 1;
 				}
 				else
 					error = 1;
 			}
 			else
 				error = 1;
 		}

 		if(!error)
 		{
 			if((data[1] & data[2] & data[3]) == 0xff)
 			{
 				data[1] = 0;
 				data[2] = 0;
 				data[3] = 0;
 				goto label1;
 			}
 			else{
 				SCCB_WR_Reg(data[1],data[2],data[3]);
 				error = 2;
 			}
 		}
 		else if(error == 1){
 			alt_putstr("CMD ERROR!!!\n");
 			error = 2;
 		}
	}

	return 0;
}

