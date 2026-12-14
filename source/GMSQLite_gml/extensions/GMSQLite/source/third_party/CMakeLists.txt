cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: SQLite 3.55.0 (public domain), unmodified, in sqlite/ (download and checksum are in VERSION.txt).
#  - gmsqlite_sqlite3.c includes it with our options; gmsqlite_names.h gives its functions a prefix.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb
#    the static libraries they link.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

add_library(tp_sqlite OBJECT "${CMAKE_CURRENT_LIST_DIR}/gmsqlite_sqlite3.c")
set_target_properties(tp_sqlite PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 99)
if(MSVC)
  target_compile_options(tp_sqlite PRIVATE /W0 /O2)
else()
  target_compile_options(tp_sqlite PRIVATE -w -O2)
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_sqlite>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
elseif(ANDROID)
  target_link_libraries(ext_third_party INTERFACE log dl android)
endif()
