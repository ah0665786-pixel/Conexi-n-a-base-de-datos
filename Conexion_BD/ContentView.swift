import SwiftUI

struct ContentView: View {
    
    let db = DatabaseManager()
    
    @State private var nombre = ""
    @State private var lista: [(id: Int, nombre: String)] = []
    @State private var idSeleccionado: Int? = nil
    @State private var mostrarAlerta = false
    @State private var nombreEditado = ""
    @State private var idAEliminar: Int? = nil
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                
                // Campo + botón guardar
                TextField("Nombre", text: $nombre)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                    .submitLabel(.done)
                    .onSubmit {
                        guard !nombre.isEmpty else { return }
                        db.insert(nombre: nombre)
                        lista = db.fetch()
                        nombre = ""
                    }
                
                Button("Guardar") {
                    guard !nombre.isEmpty else { return }
                    db.insert(nombre: nombre)
                    lista = db.fetch()
                    nombre = ""
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                
                // Lista — tap en el nombre despliega botones
                List(lista, id: \.id) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        
                        // Nombre — al tocar despliega/oculta botones
                        Text("\(item.id). \(item.nombre)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation {
                                    if idSeleccionado == item.id {
                                        idSeleccionado = nil
                                    } else {
                                        idSeleccionado = item.id
                                        nombreEditado = item.nombre
                                    }
                                }
                            }
                        
                        // Botones que aparecen al tocar el nombre
                        if idSeleccionado == item.id {
                            
                            // Campo para editar con Enter
                            TextField("Nuevo nombre", text: $nombreEditado)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .submitLabel(.done)
                                .onSubmit {
                                    guard !nombreEditado.isEmpty else { return }
                                    db.update(id: item.id, nuevoNombre: nombreEditado)
                                    lista = db.fetch()
                                    idSeleccionado = nil
                                }
                            
                            HStack(spacing: 10) {
                                
                                // Botón ACTUALIZAR
                                Button {
                                    guard !nombreEditado.isEmpty else { return }
                                    db.update(id: item.id, nuevoNombre: nombreEditado)
                                    lista = db.fetch()
                                    idSeleccionado = nil
                                } label: {
                                    Label("Editar", systemImage: "pencil")
                                        .frame(maxWidth: .infinity)
                                        .padding(8)
                                        .background(Color.orange)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                                .buttonStyle(BorderlessButtonStyle())
                                
                                // Botón ELIMINAR
                                Button {
                                    idAEliminar = item.id
                                    mostrarAlerta = true
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                        .frame(maxWidth: .infinity)
                                        .padding(8)
                                        .background(Color.red)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                                .buttonStyle(BorderlessButtonStyle())
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Mi primera conexion BD!")
            .navigationBarTitleDisplayMode(.inline)
        }
        .alert("¿Eliminar registro?", isPresented: $mostrarAlerta) {
            Button("Eliminar", role: .destructive) {
                if let id = idAEliminar {
                    db.delete(id: id)
                    lista = db.fetch()
                    idSeleccionado = nil
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Esta acción no se puede deshacer.")
        }
        .onAppear {
            db.openDatabase()
            db.createTable()
            lista = db.fetch()
        }
    }
}
