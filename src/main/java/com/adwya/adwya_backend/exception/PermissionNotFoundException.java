package com.adwya.adwya_backend.exception;

/**
 * A ajouter à ton GlobalExceptionHandler existant, sur le même modèle que
 * RoleNotFoundException / UtilisateurNotFoundException, par exemple :
 *
 * @ExceptionHandler(PermissionNotFoundException.class)
 * public ResponseEntity<ErrorResponse> handlePermissionNotFound(PermissionNotFoundException ex) {
 *     return ResponseEntity.status(HttpStatus.NOT_FOUND)
 *             .body(new ErrorResponse(404, "Not Found", ex.getMessage()));
 * }
 */
public class PermissionNotFoundException extends RuntimeException {
    public PermissionNotFoundException(String message) {
        super(message);
    }

    public PermissionNotFoundException(Long id) {
        super("Permission introuvable avec l'id: " + id);
    }
}
