cmake_minimum_required(VERSION 3.16...3.31)
project(boost_conda_repro LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# ---------------------------------------------------------------------------
# From 1.93 additional zlib and liblzma-devel is needed.
# ---------------------------------------------------------------------------
# If zlib is not present, this will fail.
find_package(Boost REQUIRED COMPONENTS iostreams)

message(STATUS "Found Boost ${Boost_VERSION} (components: iostreams)")

add_executable(test_iostreams_zlib test_iostreams_zlib.cpp)

# The linking of iostreams is what will cause the lzma error if not present.
target_link_libraries(test_iostreams_zlib PRIVATE Boost::iostreams)
