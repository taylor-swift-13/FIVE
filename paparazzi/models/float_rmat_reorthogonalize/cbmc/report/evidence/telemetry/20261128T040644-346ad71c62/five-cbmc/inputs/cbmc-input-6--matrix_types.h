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
#ifndef FIVE_REORTH_TYPES
#define FIVE_REORTH_TYPES
struct FloatVect3 {
  float x;
  float y;
  float z;
};

struct FloatRMat {
  float m[3 * 3];
};

#define VECT3_SUM_SCALED(_c, _a, _b, _s) {    \
    (_c).x = (_a).x + (_s)*(_b).x;      \
    (_c).y = (_a).y + (_s)*(_b).y;      \
    (_c).z = (_a).z + (_s)*(_b).z;      \
  }

#define VECT3_CROSS_PRODUCT(_vo, _v1, _v2) {        \
    (_vo).x = (_v1).y*(_v2).z - (_v1).z*(_v2).y;    \
    (_vo).y = (_v1).z*(_v2).x - (_v1).x*(_v2).z;    \
    (_vo).z = (_v1).x*(_v2).y - (_v1).y*(_v2).x;    \
  }

#define VECT3_DOT_PRODUCT(_v1, _v2) ((_v1).x*(_v2).x + (_v1).y*(_v2).y + (_v1).z*(_v2).z)

#define VECT3_NORM2(_v) ((_v).x*(_v).x + (_v).y*(_v).y + (_v).z*(_v).z)

#define MAT33_ELMT(_m, _row, _col) ((_m).m[(_row)*3+(_col)])

#define MAT33_ROW_VECT3_SMUL(_mat, _row, _vin, _s) {         \
    MAT33_ELMT((_mat), _row, 0) = (_vin).x * (_s);           \
    MAT33_ELMT((_mat), _row, 1) = (_vin).y * (_s);           \
    MAT33_ELMT((_mat), _row, 2) = (_vin).z * (_s);           \
  }

#define RMAT_ELMT(_rm, _row, _col) MAT33_ELMT(_rm, _row, _col)
#endif
