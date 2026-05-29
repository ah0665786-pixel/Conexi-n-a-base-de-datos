//
//  Untitled.swift
//  Conexion_BD
//
//  Created by ANGEL on 28/05/26.
//

// DatabaseManager.swift
import Foundation
import SQLite3

class DatabaseManager {
    
    var db: OpaquePointer?
    
    func openDatabase() {
        let path = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)
            .first!
            .appendingPathComponent("mibase.sqlite")
            .path
        
        if sqlite3_open(path, &db) != SQLITE_OK {
            print("Error al abrir la BD")
        }
    }
    
    func createTable() {
        let sql = """
        CREATE TABLE IF NOT EXISTS personas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL
        );
        """
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
    
    func insert(nombre: String) {
        let sql = "INSERT INTO personas (nombre) VALUES (?);"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (nombre as NSString).utf8String, -1, nil)
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
    
    func fetch() -> [(id: Int, nombre: String)] {
        var result: [(id: Int, nombre: String)] = []
        let sql = "SELECT id, nombre FROM personas;"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let nombre = String(cString: sqlite3_column_text(stmt, 1))
                result.append((id: id, nombre: nombre))
            }
        }
        sqlite3_finalize(stmt)
        return result
    }
    
    func update(id: Int, nuevoNombre: String) {
        let sql = "UPDATE personas SET nombre = ? WHERE id = ?;"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (nuevoNombre as NSString).utf8String, -1, nil)
            sqlite3_bind_int(stmt, 2, Int32(id))
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
    
    func delete(id: Int) {
        let sql = "DELETE FROM personas WHERE id = ?;"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(id))
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
}
