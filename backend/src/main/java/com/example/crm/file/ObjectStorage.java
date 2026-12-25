package com.example.crm.file;

/**
 * Private object storage port (FILE-02). Files are never served directly from this storage by a web
 * server; the API checks permissions and serves bytes only through a short-lived signed link.
 */
public interface ObjectStorage {

    void put(String key, byte[] content);

    byte[] get(String key);

    void delete(String key);
}
