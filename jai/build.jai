// Same executable + Walloc flow as Jai's examples/wasm/first.jai.
#run {
    set_build_options_dc(.{do_output = false});
    w := compiler_create_workspace("Jai + Box2D freestanding WASM64");
    options := get_build_options(w);
    copy_commonly_propagated_fields(get_build_options(), *options);
    options.output_type = .EXECUTABLE;
    options.backend = .LLVM;
    options.os_target = .WASM;
    options.cpu_target = .CUSTOM;
    options.backtrace_on_crash = .OFF;
    options.output_path = "out";
    options.output_executable_name = "jai";
    options.intermediate_path = "out/jai-intermediates";
    options.llvm_options.target_system_features = "+bulk-memory";
    options.llvm_options.enable_split_modules = false;
    options.llvm_options.function_sections = true;
    paths: [..] string;
    array_add(*paths, tprint("%modules", #filepath));
    for options.import_path array_add(*paths, it);
    options.import_path = paths;
    // Box2D is linked ONLY by the existing generated binding's #library.
    options.additional_linker_arguments = .[
        "--stack-first", "-z", "stack-size=524288", "inputs/walloc.o", "inputs/libjai_support.a",
        "inputs/libjai_sjlj.a",
        "inputs/libjai_freetype_test.a", "inputs/libfreetype.a",
    ];
    set_build_options(options, w);
    remap_import(w, "*", "Default_Allocator", "Walloc");
    add_build_file("main.jai", w);
}
#import "Basic";
#import "Compiler";
