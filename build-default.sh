#!/usr/bin/env bash
set -e

# Always run relative to the folder containing this script
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# DEFAULT to use openmp and double precision (this also sets the folder names):
BUILD_PARAMETERS="openmp-double"

# -----------------------------------------------------------------------------
# Build and install VTK-m
# -----------------------------------------------------------------------------
echo "Build and install the VTK-m codebase"
mkdir -p "VTK-m-Build-${BUILD_PARAMETERS}" Installs
cd "VTK-m-Build-${BUILD_PARAMETERS}"

cmake \
  -DCMAKE_INSTALL_PREFIX=../Installs \
  -DVTKm_USE_DOUBLE_PRECISION=ON \
  -DVTKm_ENABLE_OPENMP=ON \
  -DCMAKE_CXX_FLAGS=-fopenmp \
  -DCMAKE_BUILD_TYPE=Release \
  ../VTK-m-Source

make -j20 install

# -----------------------------------------------------------------------------
# Build and install contour_tree_augmented
# -----------------------------------------------------------------------------
echo "Build and install the main contour-tree-augmented code used by flexible-isosurfaces (the contour_visualiser)"
cd ../VTK-m-Source/examples/contour_tree_augmented/
mkdir -p "Build-${BUILD_PARAMETERS}"
cd "Build-${BUILD_PARAMETERS}"

cmake \
  -DVTKm_USE_DOUBLE_PRECISION=ON \
  -DVTKm_ENABLE_OPENMP=ON \
  -DCMAKE_CXX_FLAGS=-fopenmp \
  -DVTKm_DIR=../../../../Installs/lib/cmake/vtkm-2.1/ \
  -DCMAKE_INSTALL_PREFIX=../../../../Installs \
  ../

make -j20 install

# -----------------------------------------------------------------------------
# Build flexible isosurfaces executable
# -----------------------------------------------------------------------------
echo "Build the flexible isosurfaces executable"
cd ../../../../

mkdir -p "Build-Flexible-Isosurfaces-${BUILD_PARAMETERS}"
cd "Build-Flexible-Isosurfaces-${BUILD_PARAMETERS}"

cmake \
  -DVTKm_USE_DOUBLE_PRECISION=ON \
  -DVTKm_ENABLE_OPENMP=ON \
  -DCMAKE_CXX_FLAGS=-fopenmp \
  -DVTKm_DIR=../Installs/lib/cmake/vtkm-2.1/ \
  -DCMAKE_INSTALL_PREFIX=../Installs \
  ../VTK-m-Source/examples/contour_visualiser

make -j20
