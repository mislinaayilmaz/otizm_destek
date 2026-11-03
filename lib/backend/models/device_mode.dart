/// Bu cihazın hangi modda çalıştığı.
///
/// Aynı uygulama ebeveyn telefonunda [parent], çocuğun cihazında [child]
/// modunda açılır. İlk kurulumda [unset] olur ve kullanıcıya sorulur.
enum DeviceMode { unset, parent, child }
