#import "Basic";

size :: (id: u32) -> u64 #foreign library "jai_abi_size";
alignment :: (id: u32) -> u64 #foreign library "jai_abi_alignment";
world_offset :: (name: *u8, count: u64) -> u64 #foreign library "jai_abi_world_offset";

check_size :: ($T: Type, id: u32) -> bool {
    actual := size(id);
    if actual == size_of(T) return true;
    print("ABI mismatch: %: C size=%, Jai size=%\n", T, actual, size_of(T));
    return false;
}

check_world :: ($T: Type) -> bool {
    valid := check_size(T, 0);
    info := cast(*Type_Info_Struct) type_info(T);
    for member: info.members {
        actual := world_offset(member.name.data, cast(u64)member.name.count);
        if actual != cast(u64)member.offset_in_bytes {
            print("ABI mismatch: WorldDef.%: C offset=%, Jai offset=%\n",
                  member.name, actual, member.offset_in_bytes);
            valid = false;
        }
    }
    return valid;
}

#scope_file
library :: #library,no_dll "../out/jai_abi";
