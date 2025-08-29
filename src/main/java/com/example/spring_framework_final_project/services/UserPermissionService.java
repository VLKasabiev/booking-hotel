package com.example.spring_framework_final_project.services;

import com.example.spring_framework_final_project.entities.RoleType;
import com.example.spring_framework_final_project.entities.User;
import com.example.spring_framework_final_project.exceptions.EntityNotFoundException;
import com.example.spring_framework_final_project.exceptions.NotValidUser;
import com.example.spring_framework_final_project.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Service;

import java.text.MessageFormat;

@Service
@RequiredArgsConstructor
public class UserPermissionService {
    private final UserRepository userRepository;

    public void checkUser(Long userId, UserDetails userDetails, String errorMessage) {
        User currentUser = userRepository.findByUsername(userDetails.getUsername())
                .orElseThrow(() -> new EntityNotFoundException(MessageFormat.format(
                        "Пользователь с именем {0} не найден!", userDetails.getUsername())));

        boolean hasUserRole = currentUser.getRoles()
                .stream()
                .anyMatch(role -> RoleType.ROLE_USER.equals(role.getAuthority()));

        if (hasUserRole) {
            if (userId.equals(currentUser.getId())) {
                return;
            }

            throw new NotValidUser(MessageFormat.format(errorMessage, userId));
        }
    }
}
