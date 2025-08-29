package com.example.spring_framework_final_project.services;

import com.example.spring_framework_final_project.entities.*;
import com.example.spring_framework_final_project.exceptions.BookingUnavailable;
import com.example.spring_framework_final_project.exceptions.EntityNotFoundException;
import com.example.spring_framework_final_project.repositories.BookingRepository;
import com.example.spring_framework_final_project.repositories.RoomRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Service;

import java.text.MessageFormat;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class BookingService {
    private final BookingRepository bookingRepository;
    private final RoomRepository roomRepository;
    private final UserPermissionService userPermissionService;

    public List<Booking> findAll() {
        return bookingRepository.findAll();
    }
    public Booking findById(Long id) {
        return bookingRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException(MessageFormat.format(
                        "Бронирование с ID {0} не найдено!", id)));
    }
    public Booking roomBooking(Booking booking) {
        if (checkDates(booking.getRoom(), booking.getArrivalDate(), booking.getDepartureDate())) {
            UnavailableDate newDate = new UnavailableDate();
            newDate.setArrivalDate(booking.getArrivalDate());
            newDate.setDepartureDate(booking.getDepartureDate());
            newDate.setRoom(booking.getRoom());
            booking.getRoom().addUnavailableDate(newDate);
            roomRepository.save(booking.getRoom());
            return bookingRepository.save(booking);
        }

        throw new BookingUnavailable("Бронирование в эти даты невозможно!");
    }

    private boolean checkDates(Room room, LocalDate arrivalDate, LocalDate departureDate) {
        for (UnavailableDate date : room.getUnavailableDates()) {
            if ((arrivalDate.isAfter(date.getArrivalDate()) && arrivalDate.isBefore(date.getDepartureDate()))
             || (departureDate.isAfter(date.getArrivalDate()) && departureDate.isBefore(date.getDepartureDate()))) {
                return false;
            }
        }
        return true;
    }

    public void deleteBookingById(Long id, UserDetails userDetails) {
        String errorMessage = "Текущий пользователь не может удалять бронирования пользователя с ID: {0}";
        Long userId = findById(id).getUser().getId();
        userPermissionService.checkUser(userId, userDetails, errorMessage);
        bookingRepository.deleteById(id);
    }


}
