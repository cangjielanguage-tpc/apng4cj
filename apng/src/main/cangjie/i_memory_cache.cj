package apng

public interface IMemoryCache {
    func put(key: String, value: ApngRequest): Unit

    func get(key: String): ?ApngRequest

    func remove(key: String): ?ApngRequest

    func removeAll(): Unit

    func size(): Int64
}
