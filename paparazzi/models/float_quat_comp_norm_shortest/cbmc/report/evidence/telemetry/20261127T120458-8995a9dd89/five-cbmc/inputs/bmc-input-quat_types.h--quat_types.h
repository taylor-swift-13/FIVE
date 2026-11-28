/*
 * Copyright (C) 2008-2011  Antoine Drouin
 *               2008-2014  The Paparazzi Team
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

/* Exact selected FloatQuat and SQUARE definitions; see extraction.json. */
#ifndef FIVE_QUAT_COMP_NORMALIZE_TYPES_H
#define FIVE_QUAT_COMP_NORMALIZE_TYPES_H

#define SQUARE(_a) ((_a)*(_a))

struct FloatQuat {
  float qi;
  float qx;
  float qy;
  float qz;
};

#define QUAT_EXPLEMENTARY(b,a) {    \
    (b).qi = -(a).qi;               \
    (b).qx = -(a).qx;               \
    (b).qy = -(a).qy;               \
    (b).qz = -(a).qz;               \
  }

#endif
