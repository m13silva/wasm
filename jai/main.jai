#import "Basic";
b2 :: #import, file "modules/Box2D.jai";
abi :: #import, file "modules/Abi.jai";

wasm_malloc :: (size: s64) -> *void #foreign "malloc";
wasm_free :: (p: *void) #foreign "free";
report_result :: (result: s32, pointer_bytes: s32) #foreign "report_result";
jai_test_sjlj :: () -> s32 #foreign "jai_test_sjlj";
jai_test_freetype :: () -> s32 #foreign "jai_test_freetype";

// Preserve the original Walloc pointer and honor Box2D's alignment contract.
b2_alloc :: (size: u64, alignment: s32) -> *void #c_call {
    a := cast(u64)alignment;
    if a < 8 a = 8;
    raw := wasm_malloc(cast(s64)(size + a + 8));
    if raw == null return null;
    address := (cast(u64)raw + 8 + a - 1) & ~(a - 1);
    <<cast(**void)(address - 8) = raw;
    return cast(*void)address;
}
b2_free :: (mem: *void, size: u64) #c_call {
    if mem != null wasm_free(<<cast(**void)(cast(u64)mem - 8));
}

main :: () {
    sjlj_result := jai_test_sjlj();
    print("WASM64 native setjmp/longjmp result=%\n", sjlj_result);
    if sjlj_result != 0 {
        report_result(5, size_of(*void));
        return;
    }
    for 0..2 {
        ft_result := jai_test_freetype();
        print("FREETYPE_JAI_WASM64 result=%\n", ft_result);
        if ft_result != 0 {
            report_result(6, size_of(*void));
            return;
        }
    }
    // Do not call a struct-returning C API until its target layout is checked.
    compatible := abi.check_world(b2.WorldDef);
    if !abi.check_size(b2.BodyDef, 1) compatible = false;
    if !abi.check_size(b2.ShapeDef, 2) compatible = false;
    if !abi.check_size(b2.Polygon, 3) compatible = false;
    if !abi.check_size(b2.WorldId, 4) compatible = false;
    if !abi.check_size(b2.BodyId, 5) compatible = false;
    if !abi.check_size(b2.ShapeId, 6) compatible = false;
    if !abi.check_size(b2.Vec2, 7) compatible = false;
    if !abi.check_size(b2.Rot, 8) compatible = false;
    if !abi.check_size(b2.Transform, 9) compatible = false;
    if !compatible {
        report_result(4, size_of(*void));
        return;
    }
    b2.SetAllocator(b2_alloc, b2_free);
    result: s32 = 0;
    for run: 0..2 {
        definition := b2.DefaultWorldDef();
        definition.gravity = .{0, -10};
        definition.workerCount = 0;
        print("WorldDef size=% internal=% gravity=%,%\n", size_of(b2.WorldDef), definition.internalValue, definition.gravity.x, definition.gravity.y);
        world := b2.CreateWorld(*definition);
        ground_definition := b2.DefaultBodyDef();
        ground_definition.position = .{0, -0.5};
        ground := b2.CreateBody(world, *ground_definition);
        ground_shape_definition := b2.DefaultShapeDef();
        ground_polygon := b2.MakeBox(20, 0.5);
        b2.CreatePolygonShape(ground, *ground_shape_definition, *ground_polygon);
        body_definition := b2.DefaultBodyDef();
        body_definition.type = .dynamicBody;
        body_definition.position = .{0, 10};
        body := b2.CreateBody(world, *body_definition);
        shape_definition := b2.DefaultShapeDef();
        polygon := b2.MakeBox(0.5, 0.5);
        shape := b2.CreatePolygonShape(body, *shape_definition, *polygon);
        b2.Shape_SetDensity(shape, 1, true);
        for 0..239 b2.World_Step(world, 1.0 / 60.0, 4);
        p := b2.Body_GetPosition(body);
        print("Simulation %: final position=%,%\n", run, p.x, p.y);
        if !(p.y > 0.45 && p.y < 0.65) result = 1;
        b2.DestroyWorld(world);
        if b2.GetByteCount() != 0 result = 2;
    }
    values: [..] s32;
    for 0..99 array_add(*values, cast(s32)it);
    if values.count != 100 || values[99] != 99 result = 3;
    array_free(values);
    print("BOX2D_JAI_WASM64 result=%\n", result);
    report_result(result, size_of(*void));
}
