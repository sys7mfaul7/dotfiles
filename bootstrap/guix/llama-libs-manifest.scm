;; Optional: GC-rooted build and runtime profile for llama.cpp (Vulkan + OpenSSL), so
;; llama-server's RUNPATH does not depend on an unrooted /gnu/store path.
;; Rebuild:  guix package -p ~/.local/opt/llama-libs-profile -m bootstrap/guix/llama-libs-manifest.scm
(specifications->manifest
 '("cmake" "make" "ninja" "gcc-toolchain@14"
   "vulkan-headers" "vulkan-loader" "shaderc"
   "spirv-headers" "spirv-tools" "glslang"
   "pkg-config" "git" "coreutils" "bash"
   "findutils" "sed" "grep" "python" "openssl"))
