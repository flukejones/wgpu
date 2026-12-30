+++
category = "added"
area = "wgpu"
+++

The optional `transient-shaders` feature lets Metal applications compile owned Naga modules through `wgpu_core::device::Device::create_transient_render_pipeline`. It validates both stages, rejects tracing, returns only a failure category on error, and releases the modules after compilation.
