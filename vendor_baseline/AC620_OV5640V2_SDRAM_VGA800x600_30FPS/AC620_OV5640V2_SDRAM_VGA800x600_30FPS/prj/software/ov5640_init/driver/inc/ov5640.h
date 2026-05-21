#ifndef _ov5640_H
#define _ov5640_H

#include <stdint.h>

uint8_t OV5640_Sensor_Init(void);
uint8_t OV5640_Focus_Init(void);
uint8_t OV5640_Focus_Single(void);
uint8_t OV5640_Focus_Constant(void);

#endif






