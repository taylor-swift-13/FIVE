/*
 * Copyright (C) 2008-2014 The Paparazzi Team
 *
 * This file is part of paparazzi.
 *
 * paparazzi is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2, or (at your option)
 * any later version.
 *
 * paparazzi is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with paparazzi; see the file COPYING.  If not, see
 * <http://www.gnu.org/licenses/>.
 */
#ifndef FIVE_TILT_TWIST_TYPES
#define FIVE_TILT_TWIST_TYPES
struct FloatQuat {
  float qi;
  float qx;
  float qy;
  float qz;
};

struct FloatVect3 {
  float x;
  float y;
  float z;
};

#define SQUARE(_a) ((_a)*(_a))

#define VECT3_CROSS_PRODUCT(_vo, _v1, _v2) {        \
    (_vo).x = (_v1).y*(_v2).z - (_v1).z*(_v2).y;    \
    (_vo).y = (_v1).z*(_v2).x - (_v1).x*(_v2).z;    \
    (_vo).z = (_v1).x*(_v2).y - (_v1).y*(_v2).x;    \
  }

#define QUAT_EXPLEMENTARY(b,a) {    \
    (b).qi = -(a).qi;               \
    (b).qx = -(a).qx;               \
    (b).qy = -(a).qy;               \
    (b).qz = -(a).qz;               \
  }

#define QUAT_INVERT(_qo, _qi) {       \
    (_qo).qi =  (_qi).qi;       \
    (_qo).qx = -(_qi).qx;       \
    (_qo).qy = -(_qi).qy;       \
    (_qo).qz = -(_qi).qz;       \
  }
#endif
